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
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/wall_clock.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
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
  bool _emomReady = false;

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
      if (widget.kind == TrainingKind.emom) {
        _beginFreshEmom(notifier);
        setState(() => _emomReady = true);
        return;
      }
      if (widget.kind == TrainingKind.speedFit) {
        if (timer.running) {
          return;
        }
        notifier.reset();
        notifier.setMode(AdvancedTimerMode.stopwatch);
        return;
      }
      if (!timer.canEdit) {
        return;
      }
      notifier.setMode(AdvancedTimerMode.interval);
      if (widget.kind == TrainingKind.cardio) {
        notifier.setWork(const Duration(seconds: 45));
        notifier.setRest(const Duration(seconds: 15));
        notifier.setRounds(8);
        return;
      }
      notifier.setWork(const Duration(minutes: 2));
      notifier.setRest(const Duration(minutes: 2));
      notifier.setRounds(6);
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
                exerciseCount: next.mode == AdvancedTimerMode.emom
                    ? next.exerciseCount
                    : 0,
                kind: widget.kind,
              ),
        );
      }
    });
    final inProgress = _sessionInProgress(timer, session);
    if (widget.kind == TrainingKind.emom) {
      if (!_emomReady) {
        return Scaffold(backgroundColor: AppPalette.of(context).canvas);
      }
      return _guardLeave(
        inProgress: inProgress,
        child: Scaffold(
          backgroundColor: AppPalette.of(context).canvas,
          body: EmomSessionView(
            timer: timer,
            heart: heart,
            finished: finished,
            onStartOrPause: _startOrPause,
            onReset: () => unawaited(_confirmReset(context)),
            onSaveReps: (List<int?> reps) {
              return ref
                  .read(trainingSessionProvider.notifier)
                  .saveExerciseReps(reps);
            },
            onBack: () => unawaited(_confirmLeave()),
            onProfile: () => unawaited(_leaveToSettings()),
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
          onProfile: () => unawaited(_leaveToSettings()),
          actions: <Widget>[_shareAction(finished)],
        ),
        body: ListView(
          padding: glassContentPadding(context, const EdgeInsets.all(16)),
          children: widget.kind == TrainingKind.speedFit
              ? <Widget>[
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
                ]
              : <Widget>[
                  Text(
                    l10n.totalDuration(timerClock(timer.sessionLength)),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  WallClock(
                    active: timer.followsWallClock,
                    builder: (BuildContext context, DateTime now) {
                      return Column(
                        children: <Widget>[
                          TimerSessionProgress(
                            progress: timer.sessionProgress(now),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            timerClock(timer.shown(now)),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.displayLarge,
                          ),
                        ],
                      );
                    },
                  ),
                  Text(
                    timerPhaseLabel(l10n, timer),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      FilledButton(
                        onPressed: () => _startOrPause(),
                        child: Text(timer.running ? l10n.pause : l10n.start),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () => unawaited(_confirmReset(context)),
                        child: Text(l10n.stop),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TimerSpanStepper(
                    label: l10n.work,
                    value: timer.work,
                    enabled: timer.canEdit,
                    onChanged: ref.read(advancedTimerProvider.notifier).setWork,
                  ),
                  TimerSpanStepper(
                    label: l10n.rest,
                    value: timer.rest,
                    enabled: timer.canEdit,
                    onChanged: ref.read(advancedTimerProvider.notifier).setRest,
                  ),
                  TimerRoundStepper(
                    rounds: timer.rounds,
                    enabled: timer.canEdit,
                    onChanged: ref
                        .read(advancedTimerProvider.notifier)
                        .setRounds,
                  ),
                  const SizedBox(height: 16),
                  _heartRate(context, heart),
                  if (finished != null) ...<Widget>[
                    const SizedBox(height: 16),
                    Text(l10n.trainingFinished),
                    const SizedBox(height: 8),
                    Text(l10n.timeValue(timerClock(finished.duration))),
                    const SizedBox(height: 12),
                    TrainingSummaryChart(
                      samples: finished.samples,
                      zones: ref.watch(heartRateZonesProvider),
                      startedAt: finished.startedAt,
                      endedAt: finished.endedAt,
                    ),
                  ],
                ],
        ),
      ),
    );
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

  Future<void> _leaveToSettings() async {
    final left = await _endIfNeeded();
    if (!left || !mounted) {
      return;
    }
    context.go('/settings');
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

  void _startOrPause() {
    final timer = ref.read(advancedTimerProvider);
    final timerNotifier = ref.read(advancedTimerProvider.notifier);
    if (timer.running) {
      timerNotifier.pause();
      return;
    }
    final wanted = widget.kind == TrainingKind.emom
        ? AdvancedTimerMode.emom
        : AdvancedTimerMode.interval;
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
      final exerciseCount = timer.mode == AdvancedTimerMode.emom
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
