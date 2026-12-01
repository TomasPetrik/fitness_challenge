import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/current_heart_rate.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_skeleton.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/wall_clock.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/energy_expenditure.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/interval_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/strength_setup_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TrainingSessionPage extends ConsumerStatefulWidget {
  const TrainingSessionPage({required this.kind, super.key});

  final TrainingKind kind;

  @override
  ConsumerState<TrainingSessionPage> createState() =>
      _TrainingSessionPageState();
}

class _TrainingSessionPageState extends ConsumerState<TrainingSessionPage> {
  bool _allowLeave = false;
  bool _screenReady = false;
  bool _setupOpen = false;
  EmomPlan? _emomPlan;
  StrengthPlan? _strengthPlan;
  CardioModality? _cardioModality;

  /// Beats recorded before this screen opened belong to the previous session.
  final DateTime _openedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final timer = ref.read(advancedTimerProvider);
      final notifier = ref.read(advancedTimerProvider.notifier);
      if (_sharesSessionScreen(widget.kind)) {
        if (widget.kind == TrainingKind.emom) {
          _beginFreshEmom(notifier);
          unawaited(_restoreEmomPlan());
          return;
        }
        if (widget.kind == TrainingKind.strength) {
          _beginFreshStrength(notifier);
          unawaited(_restoreStrengthPlan());
          return;
        }
        _beginFreshInterval(notifier);
        unawaited(_restoreIntervalPlan());
        return;
      }
      if (timer.running) {
        return;
      }
      notifier.reset();
      notifier.setMode(AdvancedTimerMode.stopwatch);
    });
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(advancedTimerProvider);
    final session = ref.watch(trainingSessionProvider);
    final heart = ref.watch(heartRateMonitorProvider);
    final finished = session is TrainingSessionFinished ? session : null;
    ref.listen(advancedTimerProvider, (
      AdvancedTimer? previous,
      AdvancedTimer next,
    ) {
      final recording = ref.read(trainingSessionProvider);
      if (next.segment == TimerSegment.finished &&
          previous?.segment != TimerSegment.finished &&
          recording is TrainingSessionRecording) {
        unawaited(
          ref
              .read(trainingSessionProvider.notifier)
              .stop(
                exerciseCount:
                    next.mode == AdvancedTimerMode.emom ||
                        next.mode == AdvancedTimerMode.strength
                    ? next.exerciseCount
                    : 0,
                kind: widget.kind,
                emomCounts: _finishedEmomCounts(next),
                exerciseMoves: _finishedEmomMoves(),
              ),
        );
      }
    });
    final inProgress = _sessionInProgress(timer, session);
    if (_sharesSessionScreen(widget.kind)) {
      final l10n = context.l10n;
      final bar = GlassAppBar.page(
        darkTitle: sessionScreenTitle(l10n, widget.kind).toUpperCase(),
        showCrest: false,
        showProfile: false,
        onBack: () => unawaited(_confirmLeave()),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.tabSettings,
            onPressed: timer.canEdit ? () => unawaited(_reopenSetup()) : null,
            icon: const Icon(Icons.settings),
          ),
        ],
      );
      if (!_screenReady) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: AppPalette.of(context).canvas,
          appBar: bar,
        );
      }
      return _guardLeave(
        inProgress: inProgress,
        child: Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: AppPalette.of(context).canvas,
          appBar: bar,
          body: EmomSessionView(
            timer: timer,
            plan: widget.kind == TrainingKind.emom ? _emomPlan : null,
            strengthPlan: widget.kind == TrainingKind.strength
                ? _strengthPlan
                : null,
            cardioModality: widget.kind == TrainingKind.cardio
                ? _cardioModality
                : null,
            kind: widget.kind,
            heart: heart,
            finished: finished,
            onStartOrPause: _startOrPause,
            onReset: () => unawaited(_confirmReset(context)),
            onSaveReps: (List<int?> reps) {
              return ref
                  .read(trainingSessionProvider.notifier)
                  .saveExerciseReps(reps);
            },
            onSaveWeights: widget.kind == TrainingKind.strength
                ? (List<String> weights, List<List<int?>> setReps) {
                    return ref
                        .read(trainingSessionProvider.notifier)
                        .saveExerciseWeights(weights, setReps);
                  }
                : null,
            onDoneSet: widget.kind == TrainingKind.strength
                ? _doneStrengthSet
                : null,
            onSkipRest: widget.kind == TrainingKind.strength
                ? () => ref
                      .read(advancedTimerProvider.notifier)
                      .skipStrengthRest()
                : null,
            chartFrom: _openedAt,
          ),
        ),
      );
    }
    final l10n = context.l10n;
    return _guardLeave(
      inProgress: inProgress,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar.page(
          darkTitle: _barTitle(widget.kind, night: true),
          lightTitle: _barTitle(widget.kind, night: false),
          showCrest: false,
          showProfile: false,
          actions: <Widget>[_shareAction(finished)],
        ),
        body: ListView(
          padding: glassContentPadding(context, const EdgeInsets.all(16)),
          children: <Widget>[
            Text(l10n.speedFitInstructions, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            WallClock(
              active: timer.followsWallClock,
              builder: (BuildContext context, DateTime now) {
                return Text(
                  _sprintClock(timer.shown(now)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayLarge,
                );
              },
            ),
            if (finished != null)
              if (caloriesForAthlete(
                    switch (ref.watch(athleteProfileProvider)) {
                      AthleteProfileReady(:final profile) => profile,
                      _ => null,
                    },
                    kind: widget.kind,
                    startedAt: finished.startedAt,
                    endedAt: finished.endedAt,
                    samples: finished.samples,
                  )
                  case final int kcal) ...<Widget>[
                const SizedBox(height: 12),
                Text(l10n.caloriesValue(kcal), textAlign: TextAlign.center),
              ],
            const SizedBox(height: 24),
            _SprintButton(
              label: timer.running || timer.elapsed > Duration.zero
                  ? l10n.stop
                  : l10n.start,
              color: timer.running || timer.elapsed > Duration.zero
                  ? AppPalette.of(context).rest
                  : AppPalette.of(context).amber,
              onPressed: timer.running
                  ? _stopSprint
                  : timer.elapsed == Duration.zero
                  ? _startSprint
                  : null,
            ),
            if (!timer.running && timer.elapsed > Duration.zero)
              Center(
                child: TextButton(
                  onPressed: () {
                    ref.read(advancedTimerProvider.notifier).reset();
                  },
                  child: Text(l10n.stop),
                ),
              ),
            const SizedBox(height: 24),
            _heartRate(context, heart),
          ],
        ),
      ),
    );
  }

  List<int> _finishedEmomCounts(AdvancedTimer timer) {
    if (widget.kind != TrainingKind.emom) {
      return const <int>[];
    }
    return <int>[
      for (var number = 1; number <= timer.emomExerciseTotal; number++)
        timer.emomsFor(number),
    ];
  }

  List<String> _finishedEmomMoves() {
    final plan = _emomPlan;
    if (widget.kind != TrainingKind.emom || plan == null) {
      return const <String>[];
    }
    return <String>[for (final slot in plan.slots) slot.move.name];
  }

  Future<void> _restoreEmomPlan() async {
    final saved = await ref.read(emomPlanStoreProvider).load();
    if (!mounted) {
      return;
    }
    if (saved != null) {
      ref
          .read(advancedTimerProvider.notifier)
          .applyEmomPlan(
            counts: saved.counts,
            exerciseBreak: saved.exerciseBreak,
          );
      setState(() => _emomPlan = saved);
    }
    setState(() => _screenReady = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_askEmomSetup(leaveOnCancel: true));
      }
    });
  }

  Future<void> _askEmomSetup({required bool leaveOnCancel}) async {
    if (_setupOpen || !mounted) {
      return;
    }
    _setupOpen = true;
    final plan = await showEmomSetupDialog(context, initial: _emomPlan);
    _setupOpen = false;
    if (!mounted) {
      return;
    }
    if (plan == null) {
      if (!leaveOnCancel) {
        return;
      }
      setState(() => _allowLeave = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      });
      return;
    }
    final timer = ref.read(advancedTimerProvider);
    if (!timer.canEdit) {
      return;
    }
    ref
        .read(advancedTimerProvider.notifier)
        .applyEmomPlan(counts: plan.counts, exerciseBreak: plan.exerciseBreak);
    setState(() => _emomPlan = plan);
    await ref.read(emomPlanStoreProvider).save(plan);
  }

  Future<void> _reopenSetup() {
    return switch (widget.kind) {
      TrainingKind.emom => _askEmomSetup(leaveOnCancel: false),
      TrainingKind.strength => _askStrengthSetup(leaveOnCancel: false),
      _ => _askIntervalSetup(leaveOnCancel: false),
    };
  }

  Future<void> _restoreStrengthPlan() async {
    final saved = await ref.read(strengthPlanStoreProvider).load();
    if (!mounted) {
      return;
    }
    final plan = saved ?? StrengthPlan.standard();
    if (ref.read(advancedTimerProvider).canEdit) {
      _applyStrength(ref.read(advancedTimerProvider.notifier), plan);
    }
    setState(() {
      _strengthPlan = plan;
      _screenReady = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_askStrengthSetup(leaveOnCancel: true));
      }
    });
  }

  Future<void> _askStrengthSetup({required bool leaveOnCancel}) async {
    if (_setupOpen || !mounted) {
      return;
    }
    _setupOpen = true;
    final plan = await showStrengthSetupDialog(context, initial: _strengthPlan);
    _setupOpen = false;
    if (!mounted) {
      return;
    }
    if (plan == null) {
      if (!leaveOnCancel) {
        return;
      }
      setState(() => _allowLeave = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      });
      return;
    }
    final timer = ref.read(advancedTimerProvider);
    if (!timer.canEdit) {
      return;
    }
    _applyStrength(ref.read(advancedTimerProvider.notifier), plan);
    setState(() => _strengthPlan = plan);
    await ref.read(strengthPlanStoreProvider).save(plan);
  }

  void _applyStrength(AdvancedTimerController notifier, StrengthPlan plan) {
    notifier.applyStrengthPlan(
      sets: plan.sets,
      setLength: plan.setLength,
      setRest: plan.setRest,
      exerciseRest: plan.exerciseRest,
    );
  }

  Future<void> _restoreIntervalPlan() async {
    final saved = await ref.read(intervalPlanStoreProvider).load(widget.kind);
    if (!mounted) {
      return;
    }
    if (saved != null && ref.read(advancedTimerProvider).canEdit) {
      _applyInterval(ref.read(advancedTimerProvider.notifier), saved);
    }
    setState(() {
      if (widget.kind == TrainingKind.cardio) {
        _cardioModality = saved?.modality ?? CardioModality.airBike;
      }
      _screenReady = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_askIntervalSetup(leaveOnCancel: true));
      }
    });
  }

  Future<void> _askIntervalSetup({required bool leaveOnCancel}) async {
    if (_setupOpen || !mounted) {
      return;
    }
    _setupOpen = true;
    final timer = ref.read(advancedTimerProvider);
    final plan = await showIntervalSetupDialog(
      context,
      chooseModality: widget.kind == TrainingKind.cardio,
      initial: IntervalPlan(
        work: timer.work,
        rest: timer.rest,
        rounds: timer.rounds,
        modality: widget.kind == TrainingKind.cardio
            ? (_cardioModality ?? CardioModality.airBike)
            : null,
      ),
    );
    _setupOpen = false;
    if (!mounted) {
      return;
    }
    if (plan == null) {
      if (!leaveOnCancel) {
        return;
      }
      setState(() => _allowLeave = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      });
      return;
    }
    final current = ref.read(advancedTimerProvider);
    if (!current.canEdit) {
      return;
    }
    _applyInterval(ref.read(advancedTimerProvider.notifier), plan);
    if (widget.kind == TrainingKind.cardio) {
      setState(() => _cardioModality = plan.modality);
    }
    await ref.read(intervalPlanStoreProvider).save(widget.kind, plan);
  }

  void _applyInterval(AdvancedTimerController notifier, IntervalPlan plan) {
    notifier.setWork(plan.work);
    notifier.setRest(plan.rest);
    notifier.setRounds(plan.rounds);
  }

  bool _sharesSessionScreen(TrainingKind kind) {
    return switch (kind) {
      TrainingKind.emom ||
      TrainingKind.gold ||
      TrainingKind.silver ||
      TrainingKind.bronze ||
      TrainingKind.cardio ||
      TrainingKind.strength => true,
      TrainingKind.speedFit => false,
    };
  }

  void _beginFreshInterval(AdvancedTimerController notifier) {
    notifier.reset();
    ref.read(trainingSessionProvider.notifier).discard();
    notifier.setMode(AdvancedTimerMode.interval);
    _applyInterval(notifier, IntervalPlan.defaults(widget.kind));
  }

  void _beginFreshStrength(AdvancedTimerController notifier) {
    notifier.reset();
    ref.read(trainingSessionProvider.notifier).discard();
    notifier.setMode(AdvancedTimerMode.strength);
    _applyStrength(notifier, StrengthPlan.standard());
  }

  void _beginFreshEmom(AdvancedTimerController notifier) {
    notifier.reset();
    ref.read(trainingSessionProvider.notifier).discard();
    notifier.setMode(AdvancedTimerMode.emom);
    notifier.setExerciseCount(6);
    notifier.setEmomsPerExercise(AdvancedTimer.defaultEmomsPerExercise);
    notifier.setExerciseBreak(Duration.zero);
  }

  Widget _guardLeave({required bool inProgress, required Widget child}) {
    return PopScope(
      canPop: _allowLeave || !inProgress,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        unawaited(_confirmLeave());
      },
      child: child,
    );
  }

  bool _sessionInProgress(AdvancedTimer timer, TrainingSessionState session) {
    if (session is TrainingSessionFinished) {
      return false;
    }
    if (session is TrainingSessionRecording) {
      return true;
    }
    return timer.segment != TimerSegment.ready &&
        timer.segment != TimerSegment.finished;
  }

  Future<void> _confirmLeave() async {
    final left = await _endIfNeeded();
    if (!left || !mounted) {
      return;
    }
    setState(() => _allowLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    });
  }

  Future<bool> _endIfNeeded() async {
    final timer = ref.read(advancedTimerProvider);
    final session = ref.read(trainingSessionProvider);
    if (_allowLeave || !_sessionInProgress(timer, session)) {
      return true;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(l10n.endSessionTitle),
          content: Text(l10n.endSessionDiscardBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.endSession),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return false;
    }
    ref.read(advancedTimerProvider.notifier).reset();
    ref.read(trainingSessionProvider.notifier).discard();
    return true;
  }

  String _barTitle(TrainingKind kind, {required bool night}) {
    if (kind == TrainingKind.gold && !night) {
      return 'Fitness Gold';
    }
    return kind.label;
  }

  Widget _shareAction(TrainingSessionFinished? finished) {
    final recorded = finished != null && finished.samples.isNotEmpty;
    if (!recorded) {
      return IconButton(
        tooltip: context.l10n.exportAfterRecording,
        onPressed: null,
        icon: const Icon(Icons.ios_share),
      );
    }
    return TrainingExportMenu(
      training: SavedTraining.recorded(
        startedAt: finished.startedAt,
        endedAt: finished.endedAt,
        samples: finished.samples,
      ),
    );
  }

  void _startSprint() {
    final timer = ref.read(advancedTimerProvider);
    final notifier = ref.read(advancedTimerProvider.notifier);
    if (timer.canEdit && timer.mode != AdvancedTimerMode.stopwatch) {
      notifier.setMode(AdvancedTimerMode.stopwatch);
    }
    notifier.start(immediate: true);
    if (ref.read(trainingSessionProvider) is! TrainingSessionRecording) {
      ref.read(trainingSessionProvider.notifier).start();
    }
  }

  void _stopSprint() {
    ref.read(advancedTimerProvider.notifier).pause();
    if (ref.read(trainingSessionProvider) is TrainingSessionRecording) {
      unawaited(
        ref.read(trainingSessionProvider.notifier).stop(kind: widget.kind),
      );
    }
  }

  Widget _heartRate(
    BuildContext context,
    HeartRateMonitorState heart, {
    bool compact = false,
    double? chartHeight,
  }) {
    if (heart is HeartRateMonitorChecking ||
        heart is HeartRateMonitorScanning ||
        heart is HeartRateMonitorConnecting ||
        (heart is HeartRateMonitorLive && heart.session.latest == null)) {
      return HeartRateSkeleton(showReadout: !compact, chartHeight: chartHeight);
    }
    if (heart is HeartRateMonitorLive) {
      return _LiveHeartRate(
        state: heart,
        compact: compact,
        chartHeight: chartHeight,
      );
    }
    return _UnavailableHeartRate(
      onFind: () => context.push('/heart-rate/devices'),
      chartHeight: chartHeight,
    );
  }

  void _doneStrengthSet() {
    if (ref.read(trainingSessionProvider) is! TrainingSessionRecording) {
      ref.read(trainingSessionProvider.notifier).start();
    }
    ref.read(advancedTimerProvider.notifier).completeStrengthSet();
  }

  void _startOrPause() {
    final timer = ref.read(advancedTimerProvider);
    final timerNotifier = ref.read(advancedTimerProvider.notifier);
    if (timer.running) {
      timerNotifier.pause();
      return;
    }
    final wanted = switch (widget.kind) {
      TrainingKind.emom => AdvancedTimerMode.emom,
      TrainingKind.strength => AdvancedTimerMode.strength,
      _ => AdvancedTimerMode.interval,
    };
    if (timer.canEdit && timer.mode != wanted) {
      timerNotifier.setMode(wanted);
    }
    timerNotifier.start();
    if (ref.read(trainingSessionProvider) is! TrainingSessionRecording) {
      ref.read(trainingSessionProvider.notifier).start();
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final l10n = context.l10n;
        return AlertDialog(
          title: Text(l10n.endTimerTitle),
          content: Text(l10n.endTimerRecordingBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.stop),
            ),
          ],
        );
      },
    );
    if ((confirmed ?? false) && context.mounted) {
      final timer = ref.read(advancedTimerProvider);
      final exerciseCount =
          timer.mode == AdvancedTimerMode.emom ||
              timer.mode == AdvancedTimerMode.strength
          ? timer.exerciseCount
          : 0;
      ref.read(advancedTimerProvider.notifier).reset();
      if (ref.read(trainingSessionProvider) is TrainingSessionRecording) {
        await ref
            .read(trainingSessionProvider.notifier)
            .stop(exerciseCount: exerciseCount, kind: widget.kind);
      }
    }
  }
}

class _SprintButton extends StatelessWidget {
  const _SprintButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 220,
        height: 220,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            disabledBackgroundColor: color.withValues(alpha: 0.7),
            foregroundColor: AppPalette.of(context).onPhase(color),
            disabledForegroundColor: AppPalette.of(context).onPhase(color),
            shape: const CircleBorder(),
            textStyle: const TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              fontVariations: <FontVariation>[FontVariation('wght', 700)],
            ),
          ),
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
    );
  }
}

String _sprintClock(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final tenths = duration.inMilliseconds.remainder(1000) ~/ 100;
  return '$minutes:$seconds.$tenths';
}

class _LiveHeartRate extends ConsumerWidget {
  const _LiveHeartRate({
    required this.state,
    this.compact = false,
    this.chartHeight,
  });

  final HeartRateMonitorLive state;
  final bool compact;
  final double? chartHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bpm = state.session.latest?.bpm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (compact)
          Text(
            bpm == null ? '--' : '$bpm',
            style: Theme.of(context).textTheme.titleLarge,
          )
        else
          CurrentHeartRate(bpm: bpm),
        HeartRateChart(
          samples: state.session.chartSamples,
          zones: ref.watch(heartRateZonesProvider),
          startedAt: state.connectedAt,
          chartHeight: chartHeight,
        ),
      ],
    );
  }
}

class _UnavailableHeartRate extends ConsumerWidget {
  const _UnavailableHeartRate({required this.onFind, this.chartHeight});

  final VoidCallback onFind;
  final double? chartHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        IgnorePointer(
          child: HeartRateChart(
            samples: const <HeartRateMeasurement>[],
            zones: ref.watch(heartRateZonesProvider),
            style: HeartRateChartStyle.mask,
            chartHeight: chartHeight,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                context.l10n.connectStrapHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppPalette.of(context).onSurface),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onFind,
                child: Text(context.l10n.findStrap),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
