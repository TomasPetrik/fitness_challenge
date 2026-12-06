import 'dart:async';
import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/wall_clock.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_intro_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/short_training.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/cardio_modality_name.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/cardio_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_reps_form.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_weights_form.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/interval_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/short_training_save_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/speed_fit_course_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/strength_setup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_end_screen.dart';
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
  bool _speedFitIntroChecked = false;
  EmomPlan? _emomPlan;
  StrengthPlan? _strengthPlan;
  CardioSetup? _cardio;

  /// Beats recorded before this screen opened belong to the previous session.
  final DateTime _openedAt = DateTime.now();

  Future<bool?>? _shortChoice;
  var _shortChoiceApplied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (widget.kind == TrainingKind.speedFit) {
        unawaited(_showSpeedFitIntroOnce());
      }
      if (widget.kind == TrainingKind.lightCardio) {
        final notifier = ref.read(advancedTimerProvider.notifier);
        notifier.reset();
        ref.read(trainingSessionProvider.notifier).discard();
        notifier.setMode(AdvancedTimerMode.stopwatch);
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
        if (widget.kind == TrainingKind.cardio) {
          _beginFreshInterval(notifier);
          unawaited(_restoreCardioPlan());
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
                exerciseCount: _finishedExerciseCount(next),
                kind: _savedKind,
                emomCounts: _finishedEmomCounts(next),
                exerciseMoves: _finishedMoves(),
                exerciseSetReps: _finishedStrengthSets(next),
                effortSpans: _effortSpans(),
              ),
        );
      }
    });
    ref.listen(trainingSessionProvider, (
      TrainingSessionState? previous,
      TrainingSessionState next,
    ) {
      if (next is! TrainingSessionFinished || !next.awaitingSaveChoice) {
        return;
      }
      if (previous is TrainingSessionFinished && previous.awaitingSaveChoice) {
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final current = ref.read(trainingSessionProvider);
        if (current is TrainingSessionFinished && current.awaitingSaveChoice) {
          unawaited(_applyShortChoice());
        }
      });
    });
    final inProgress = _sessionInProgress(timer, session);
    if (finished != null) {
      return _guardLeave(
        inProgress: inProgress,
        child: TrainingEndScreen(
          training: finished.toSaved(),
          onBack: () => unawaited(_confirmLeave()),
          footer: _endFooter(finished),
        ),
      );
    }
    if (widget.kind == TrainingKind.lightCardio || _showingZone2) {
      if (widget.kind == TrainingKind.cardio && !_screenReady) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: AppPalette.of(context).canvas,
          appBar: GlassAppBar.page(
            darkTitle: context.l10n.lightCardioSessionTitle.toUpperCase(),
            lightTitle: context.l10n.lightCardioSessionTitle.toUpperCase(),
            showCrest: false,
            showProfile: false,
            onBack: () => unawaited(_confirmLeave()),
          ),
        );
      }
      return _lightCardioScreen(
        timer: timer,
        heart: heart,
        inProgress: inProgress,
        zoneMinutes: _cardio?.zone.minutes,
        modality: _cardio?.zone.modality,
        onSettings: widget.kind == TrainingKind.cardio
            ? () => unawaited(_reopenSetup())
            : null,
      );
    }
    if (_sharesSessionScreen(widget.kind)) {
      final l10n = context.l10n;
      final bar = GlassAppBar.page(
        darkTitle: _sessionHeading(l10n).toUpperCase(),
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
                ? _activeModality
                : null,
            kind: _savedKind,
            heart: heart,
            onStartOrPause: _startOrPause,
            onReset: () => unawaited(_confirmReset(context)),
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
    final zones = ref.watch(heartRateZonesProvider);
    return _guardLeave(
      inProgress: inProgress,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar.page(
          darkTitle: _barTitle(widget.kind, night: true),
          lightTitle: _barTitle(widget.kind, night: false),
          showCrest: false,
          showProfile: false,
          actions: <Widget>[
            if (!timer.running && timer.elapsed > Duration.zero)
              TextButton(
                onPressed: () => unawaited(_finishSprintForReset()),
                child: Text(l10n.reset),
              ),
            IconButton(
              tooltip: l10n.speedFitAbout,
              onPressed: () => unawaited(showSpeedFitCourseDialog(context)),
              icon: const Icon(Icons.info_outline),
            ),
          ],
        ),
        body: ListView(
          padding: glassContentPadding(
            context,
            const EdgeInsets.fromLTRB(16, 8, 16, 16),
          ),
          children: <Widget>[
            Center(
              child: SessionTelemetryChip(
                deviceName: heart is HeartRateMonitorLive
                    ? heart.device.name
                    : null,
                onTap: heart is HeartRateMonitorLive
                    ? null
                    : () => context.push('/heart-rate/devices'),
              ),
            ),
            const SizedBox(height: 8),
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
            const SizedBox(height: 24),
            _SprintStage(
              readout: SessionHeartReadout(
                heart: heart,
                zones: zones,
                chartFrom: _openedAt,
              ),
              button: _SprintButton(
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
            ),
            const SizedBox(height: 24),
            SessionHeartCard(heart: heart, zones: zones, chartFrom: _openedAt),
          ],
        ),
      ),
    );
  }

  Future<void> _showSpeedFitIntroOnce() async {
    if (_speedFitIntroChecked) {
      return;
    }
    _speedFitIntroChecked = true;
    final store = ref.read(speedFitIntroStoreProvider);
    final seen = await store.hasSeen();
    if (!mounted || seen) {
      return;
    }
    final shown = showSpeedFitCourseDialog(context);
    await store.markSeen();
    await shown;
  }

  int _finishedExerciseCount(AdvancedTimer timer) {
    final counted =
        timer.mode == AdvancedTimerMode.emom ||
        timer.mode == AdvancedTimerMode.strength;
    return counted ? timer.exerciseCount : 0;
  }

  List<List<int?>> _finishedStrengthSets(AdvancedTimer timer) {
    if (widget.kind != TrainingKind.strength) {
      return const <List<int?>>[];
    }
    final lifts = timer.exerciseCount;
    final sets = timer.rounds;
    if (lifts <= 0 || sets <= 0) {
      return const <List<int?>>[];
    }
    return <List<int?>>[
      for (var lift = 0; lift < lifts; lift++) List<int?>.filled(sets, null),
    ];
  }

  List<EffortSpan> _effortSpans() {
    return <EffortSpan>[
      for (final TimedPiece piece
          in ref.read(advancedTimerProvider.notifier).effortPieces())
        EffortSpan(
          phase: piece.work ? EffortPhase.work : EffortPhase.rest,
          exercise: piece.exercise,
          round: piece.round,
          startedAt: piece.startedAt,
          endedAt: piece.endedAt,
          prescribedSeconds: piece.prescribedSeconds,
        ),
    ];
  }

  List<String> _finishedMoves() {
    if (widget.kind == TrainingKind.strength) {
      final plan = _strengthPlan ?? StrengthPlan.standard();
      return <String>[for (final move in plan.moves) move.name];
    }
    return _finishedEmomMoves();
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
    await ref.read(trainingPlanSyncProvider).ensurePresent(TrainingKind.emom);
    if (!mounted) {
      return;
    }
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
    unawaited(ref.read(trainingPlanSyncProvider).push());
  }

  Future<void> _reopenSetup() {
    return switch (widget.kind) {
      TrainingKind.emom => _askEmomSetup(leaveOnCancel: false),
      TrainingKind.strength => _askStrengthSetup(leaveOnCancel: false),
      TrainingKind.cardio => _askCardioSetup(leaveOnCancel: false),
      _ => _askIntervalSetup(leaveOnCancel: false),
    };
  }

  Future<void> _restoreStrengthPlan() async {
    await ref
        .read(trainingPlanSyncProvider)
        .ensurePresent(TrainingKind.strength);
    if (!mounted) {
      return;
    }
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
    unawaited(ref.read(trainingPlanSyncProvider).push());
  }

  void _applyStrength(AdvancedTimerController notifier, StrengthPlan plan) {
    notifier.applyStrengthPlan(
      sets: plan.sets,
      setLength: plan.setLength,
      setRest: plan.setRest,
      exerciseRest: plan.exerciseRest,
    );
  }

  bool get _showingZone2 =>
      widget.kind == TrainingKind.cardio && _cardio?.mode == CardioMode.zone2;

  /// Zone 2 stays out of the interval progress chart.
  TrainingKind get _savedKind {
    if (_showingZone2) {
      return TrainingKind.lightCardio;
    }
    return widget.kind;
  }

  CardioModality? get _activeModality {
    final setup = _cardio;
    if (setup == null) {
      return null;
    }
    return switch (setup.mode) {
      CardioMode.sprint => setup.sprint.modality,
      CardioMode.steady => setup.steady.modality,
      CardioMode.zone2 => setup.zone.modality,
    };
  }

  String _sessionHeading(AppLocalizations l10n) {
    final setup = _cardio;
    if (widget.kind == TrainingKind.cardio && setup != null) {
      return cardioModeTitle(l10n, setup.mode);
    }
    return sessionScreenTitle(l10n, widget.kind);
  }

  Future<void> _restoreCardioPlan() async {
    await ref.read(trainingPlanSyncProvider).ensurePresent(TrainingKind.cardio);
    if (!mounted) {
      return;
    }
    final saved = await ref.read(cardioPlanStoreProvider).load();
    if (!mounted) {
      return;
    }
    final setup = saved ?? CardioSetup.standard();
    if (ref.read(advancedTimerProvider).canEdit) {
      _applyCardio(ref.read(advancedTimerProvider.notifier), setup);
    }
    setState(() {
      _cardio = setup;
      _screenReady = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_askCardioSetup(leaveOnCancel: true));
      }
    });
  }

  Future<void> _askCardioSetup({required bool leaveOnCancel}) async {
    if (_setupOpen || !mounted) {
      return;
    }
    _setupOpen = true;
    final plan = await showCardioSetupDialog(context, initial: _cardio);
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
    _applyCardio(ref.read(advancedTimerProvider.notifier), plan);
    setState(() => _cardio = plan);
    await ref.read(cardioPlanStoreProvider).save(plan);
    unawaited(ref.read(trainingPlanSyncProvider).push());
  }

  void _applyCardio(AdvancedTimerController notifier, CardioSetup setup) {
    final interval = setup.interval;
    if (interval == null) {
      notifier.setMode(AdvancedTimerMode.stopwatch);
      return;
    }
    notifier.applyCardioPlan(
      work: interval.work,
      rest: interval.rest,
      rounds: interval.rounds,
    );
  }

  Future<void> _restoreIntervalPlan() async {
    await ref.read(trainingPlanSyncProvider).ensurePresent(widget.kind);
    if (!mounted) {
      return;
    }
    final saved = await ref.read(intervalPlanStoreProvider).load(widget.kind);
    if (!mounted) {
      return;
    }
    if (saved != null && ref.read(advancedTimerProvider).canEdit) {
      _applyInterval(ref.read(advancedTimerProvider.notifier), saved);
    }
    setState(() => _screenReady = true);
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
      initial: IntervalPlan(
        work: timer.work,
        rest: timer.rest,
        rounds: timer.rounds,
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
    await ref.read(intervalPlanStoreProvider).save(widget.kind, plan);
    unawaited(ref.read(trainingPlanSyncProvider).push());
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
      TrainingKind.speedFit || TrainingKind.lightCardio => false,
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
      return session.awaitingSaveChoice;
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
    if (session is TrainingSessionFinished && session.awaitingSaveChoice) {
      await _applyShortChoice();
      if (!mounted) {
        return false;
      }
      final after = ref.read(trainingSessionProvider);
      return after is! TrainingSessionFinished || !after.awaitingSaveChoice;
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

  Widget? _endFooter(TrainingSessionFinished finished) {
    if (widget.kind == TrainingKind.strength) {
      final plan = _strengthPlan;
      if (plan == null) {
        return null;
      }
      return ExerciseWeightsForm(
        labels: <String>[
          for (final move in plan.moves) standardMoveTitle(context.l10n, move),
        ],
        sets: plan.sets,
        onSave: (List<String> weights, List<List<int?>> setReps) {
          return ref
              .read(trainingSessionProvider.notifier)
              .saveExerciseWeights(weights, setReps);
        },
      );
    }
    if (finished.exerciseCount <= 0) {
      return null;
    }
    return ExerciseRepsForm(
      exerciseCount: finished.exerciseCount,
      onSave: (List<int?> reps) {
        return ref
            .read(trainingSessionProvider.notifier)
            .saveExerciseReps(reps);
      },
    );
  }

  Widget _lightCardioScreen({
    required AdvancedTimer timer,
    required HeartRateMonitorState heart,
    required bool inProgress,
    int? zoneMinutes,
    CardioModality? modality,
    VoidCallback? onSettings,
  }) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final zones = ref.watch(heartRateZonesProvider);
    final running = timer.running;
    final live =
        running ||
        ref.watch(trainingSessionProvider) is TrainingSessionRecording;
    final title = l10n.lightCardioSessionTitle.toUpperCase();
    final actionColor = live ? palette.rest : palette.amber;
    return _guardLeave(
      inProgress: inProgress,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: palette.canvas,
        appBar: GlassAppBar.page(
          darkTitle: title,
          lightTitle: title,
          showCrest: false,
          showProfile: false,
          onBack: () => unawaited(_confirmLeave()),
          actions: onSettings == null
              ? null
              : <Widget>[
                  IconButton(
                    tooltip: l10n.tabSettings,
                    onPressed: timer.canEdit ? onSettings : null,
                    icon: const Icon(Icons.settings),
                  ),
                ],
        ),
        body: ListView(
          padding: glassContentPadding(
            context,
            const EdgeInsets.fromLTRB(16, 8, 16, 16),
          ),
          children: <Widget>[
            Center(
              child: SessionTelemetryChip(
                deviceName: heart is HeartRateMonitorLive
                    ? heart.device.name
                    : null,
                onTap: heart is HeartRateMonitorLive
                    ? null
                    : () => context.push('/heart-rate/devices'),
              ),
            ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.surfaceLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (modality != null) ...<Widget>[
                      Text(
                        cardioModalityName(l10n, modality).toUpperCase(),
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: palette.rest,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (zoneMinutes != null) ...<Widget>[
                      Text(
                        l10n.cardioMinutes(zoneMinutes),
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: palette.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      l10n.lightCardioIntro,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: palette.onSurface,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: actionColor,
                  foregroundColor: palette.onPhase(actionColor),
                  textStyle: const TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                onPressed: live ? _stopSprint : _startSprint,
                child: Text((live ? l10n.stop : l10n.start).toUpperCase()),
              ),
            ),
            const SizedBox(height: 20),
            WallClock(
              active: timer.followsWallClock,
              builder: (BuildContext context, DateTime now) {
                return Text(
                  _simpleClock(timer.shown(now)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayLarge,
                );
              },
            ),
            const SizedBox(height: 16),
            SessionHeartCard(heart: heart, zones: zones, chartFrom: _openedAt),
          ],
        ),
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
        ref
            .read(trainingSessionProvider.notifier)
            .stop(kind: _savedKind, effortSpans: _effortSpans()),
      );
    }
  }

  /// Clears the sprint. A result under two minutes is kept only after a choice.
  /// Returns false when that question is dismissed.
  Future<bool> _finishSprintForReset() async {
    final session = ref.read(trainingSessionProvider);
    if (session is TrainingSessionFinished && session.awaitingSaveChoice) {
      await _applyShortChoice();
      if (!mounted) {
        return false;
      }
      final after = ref.read(trainingSessionProvider);
      if (after is TrainingSessionFinished && after.awaitingSaveChoice) {
        return false;
      }
    }
    if (!mounted) {
      return false;
    }
    ref.read(advancedTimerProvider.notifier).reset();
    ref.read(trainingSessionProvider.notifier).discard();
    return true;
  }

  Future<void> _applyShortChoice() async {
    final decision = _shortChoice ??= showShortTrainingSaveDialog(context);
    final save = await decision;
    if (!mounted || _shortChoiceApplied) {
      return;
    }
    final current = ref.read(trainingSessionProvider);
    if (current is! TrainingSessionFinished || !current.awaitingSaveChoice) {
      _shortChoice = null;
      return;
    }
    if (save == null) {
      _shortChoice = null;
      return;
    }
    _shortChoiceApplied = true;
    _shortChoice = null;
    if (save) {
      await ref.read(trainingSessionProvider.notifier).persistFinished();
    } else {
      ref.read(advancedTimerProvider.notifier).reset();
      ref.read(trainingSessionProvider.notifier).discard();
    }
    _shortChoiceApplied = false;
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
    final session = ref.read(trainingSessionProvider);
    if (session is TrainingSessionRecording &&
        trainingNeedsSaveChoice(DateTime.now().difference(session.startedAt))) {
      final save = await showShortTrainingSaveDialog(
        context,
        allowCancel: true,
      );
      if (save == null || !context.mounted) {
        return;
      }
      final timer = ref.read(advancedTimerProvider);
      final exerciseCount = _finishedExerciseCount(timer);
      final emomCounts = _finishedEmomCounts(timer);
      final exerciseMoves = _finishedMoves();
      final strengthSets = _finishedStrengthSets(timer);
      final List<EffortSpan> spans = _effortSpans();
      ref.read(advancedTimerProvider.notifier).reset();
      if (!save) {
        ref.read(trainingSessionProvider.notifier).discard();
        return;
      }
      await ref
          .read(trainingSessionProvider.notifier)
          .stop(
            exerciseCount: exerciseCount,
            kind: _savedKind,
            emomCounts: emomCounts,
            exerciseMoves: exerciseMoves,
            exerciseSetReps: strengthSets,
            effortSpans: spans,
            persist: false,
          );
      await ref.read(trainingSessionProvider.notifier).persistFinished();
      return;
    }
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
      final exerciseCount = _finishedExerciseCount(timer);
      final emomCounts = _finishedEmomCounts(timer);
      final exerciseMoves = _finishedMoves();
      final strengthSets = _finishedStrengthSets(timer);
      final List<EffortSpan> spans = _effortSpans();
      ref.read(advancedTimerProvider.notifier).reset();
      if (ref.read(trainingSessionProvider) is TrainingSessionRecording) {
        await ref
            .read(trainingSessionProvider.notifier)
            .stop(
              exerciseCount: exerciseCount,
              kind: _savedKind,
              emomCounts: emomCounts,
              exerciseMoves: exerciseMoves,
              exerciseSetReps: strengthSets,
              effortSpans: spans,
            );
      }
    }
  }
}

/// Start circle with the heart readout in the same corner as on EMOM.
class _SprintStage extends StatelessWidget {
  const _SprintStage({required this.readout, required this.button});

  final Widget readout;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final diameter = math.min(
          MediaQuery.sizeOf(context).width * 3 / 5,
          constraints.maxWidth,
        );
        final side = (constraints.maxWidth - diameter) / 2;
        return SizedBox(
          width: constraints.maxWidth,
          height: diameter,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(width: diameter, height: diameter, child: button),
              if (side > 8)
                Positioned(
                  left: 0,
                  top: 4,
                  width: side,
                  child: Align(alignment: Alignment.topRight, child: readout),
                ),
            ],
          ),
        );
      },
    );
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
    final onColor = AppPalette.of(context).onPhase(color);
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        disabledBackgroundColor: color.withValues(alpha: 0.7),
        foregroundColor: onColor,
        disabledForegroundColor: onColor,
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 64,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          fontVariations: <FontVariation>[FontVariation('wght', 700)],
        ),
      ),
      onPressed: onPressed,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(label.toUpperCase()),
        ),
      ),
    );
  }
}

String _simpleClock(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

String _sprintClock(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final tenths = duration.inMilliseconds.remainder(1000) ~/ 100;
  return '$minutes:$seconds.$tenths';
}
