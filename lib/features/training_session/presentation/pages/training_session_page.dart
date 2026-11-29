import 'dart:async';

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
import 'package:fitness_challenge/features/timer/presentation/widgets/phase_clock.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_reps_form.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final timer = ref.read(advancedTimerProvider);
      final notifier = ref.read(advancedTimerProvider.notifier);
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
      notifier.setMode(
        widget.kind == TrainingKind.emom
            ? AdvancedTimerMode.emom
            : AdvancedTimerMode.interval,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(advancedTimerProvider);
    final session = ref.watch(trainingSessionProvider);
    final heart = ref.watch(heartRateMonitorProvider);
    final now = DateTime.now();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Training'),
        actions: <Widget>[_shareAction(finished)],
      ),
      body: widget.kind == TrainingKind.emom
          ? _emomBody(context, timer, now, heart, finished)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: widget.kind == TrainingKind.speedFit
                  ? <Widget>[
                      const Text(
                        '3 exercises, 10 repetitions each. Finish as fast as you can.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _sprintClock(timer.shown(now)),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: 24),
                      _SprintButton(
                        label: timer.running || timer.elapsed > Duration.zero
                            ? 'Stop'
                            : 'Start',
                        color: timer.running || timer.elapsed > Duration.zero
                            ? const Color(0xFFC62828)
                            : const Color(0xFF2E7D32),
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
                            child: const Text('Reset'),
                          ),
                        ),
                      const SizedBox(height: 24),
                      _heartRate(context, heart),
                    ]
                  : <Widget>[
                      Text(
                        'Total ${timerClock(timer.sessionLength)}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TimerSessionProgress(
                        progress: timer.sessionProgress(now),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        timerClock(timer.shown(now)),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      Text(timerPhaseLabel(timer), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          FilledButton(
                            onPressed: () => _startOrPause(),
                            child: Text(timer.running ? 'Pause' : 'Start'),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: () => unawaited(_confirmReset(context)),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TimerSpanStepper(
                        label: 'Work',
                        value: timer.work,
                        enabled: timer.canEdit,
                        onChanged: ref
                            .read(advancedTimerProvider.notifier)
                            .setWork,
                      ),
                      TimerSpanStepper(
                        label: 'Rest',
                        value: timer.rest,
                        enabled: timer.canEdit,
                        onChanged: ref
                            .read(advancedTimerProvider.notifier)
                            .setRest,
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
                        const Text('Training finished.'),
                        const SizedBox(height: 8),
                        Text('Time ${timerClock(finished.duration)}'),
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
    );
  }

  Widget _shareAction(TrainingSessionFinished? finished) {
    final recorded = finished != null && finished.samples.isNotEmpty;
    if (!recorded) {
      return const IconButton(
        tooltip: 'Export after the training is recorded',
        onPressed: null,
        icon: Icon(Icons.ios_share),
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

  Widget _emomBody(
    BuildContext context,
    AdvancedTimer timer,
    DateTime now,
    HeartRateMonitorState heart,
    TrainingSessionFinished? finished,
  ) {
    final notifier = ref.read(advancedTimerProvider.notifier);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          children: <Widget>[
            Text(
              'Total ${timerClock(timer.sessionLength)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (timer.canEdit) ...<Widget>[
              TimerCountStepper(
                label: 'Exercises',
                value: timer.exerciseCount,
                enabled: true,
                onChanged: notifier.setExerciseCount,
              ),
              TimerCountStepper(
                label: 'EMOMs each',
                value: timer.emomsPerExercise,
                enabled: true,
                onChanged: notifier.setEmomsPerExercise,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                title: const Text('Break between exercises'),
                value: timer.exerciseBreak > Duration.zero,
                onChanged: (bool enabled) {
                  notifier.setExerciseBreak(
                    enabled ? const Duration(seconds: 15) : Duration.zero,
                  );
                },
              ),
              if (timer.exerciseBreak > Duration.zero)
                TimerSpanStepper(
                  label: 'Break',
                  value: timer.exerciseBreak,
                  enabled: true,
                  onChanged: notifier.setExerciseBreak,
                ),
            ],
            PhaseClock(
              time: _ringClock(timer.shown(now)),
              progress: timer.segmentProgress(now),
              color: timerPhaseColor(timer) ?? const Color(0xFF9E9E9E),
              actions: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: _emomActionStyle,
                    ),
                    onPressed: _startOrPause,
                    child: Text(timer.running ? 'Pause' : 'Start'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: _emomActionStyle,
                    ),
                    onPressed: () => unawaited(_confirmReset(context)),
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
            Text(
              timerPhaseLabel(timer),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final room = (constraints.maxHeight - 36).clamp(
                    80.0,
                    double.infinity,
                  );
                  final chartHeight = finished == null
                      ? room
                      : room.clamp(80.0, 180.0);
                  return ListView(
                    padding: EdgeInsets.zero,
                    physics: finished == null
                        ? const NeverScrollableScrollPhysics()
                        : const ClampingScrollPhysics(),
                    children: <Widget>[
                      _heartRate(
                        context,
                        heart,
                        compact: true,
                        chartHeight: chartHeight,
                      ),
                      if (finished != null) ...<Widget>[
                        const SizedBox(height: 12),
                        const Text('Training finished.'),
                        const SizedBox(height: 8),
                        Text('Time ${timerClock(finished.duration)}'),
                        const SizedBox(height: 12),
                        TrainingSummaryChart(
                          samples: finished.samples,
                          zones: ref.watch(heartRateZonesProvider),
                          startedAt: finished.startedAt,
                          endedAt: finished.endedAt,
                        ),
                        if (finished.exerciseCount > 0) ...<Widget>[
                          const SizedBox(height: 16),
                          ExerciseRepsForm(
                            exerciseCount: finished.exerciseCount,
                            onSave: (List<int?> reps) {
                              return ref
                                  .read(trainingSessionProvider.notifier)
                                  .saveExerciseReps(reps);
                            },
                          ),
                        ],
                      ],
                    ],
                  );
                },
              ),
            ),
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
        return AlertDialog(
          title: const Text('End the timer?'),
          content: const Text(
            'The current timer will stop and reset. A recording in progress is saved.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Reset'),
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
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            shape: const CircleBorder(),
            textStyle: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
    );
  }
}

String _ringClock(Duration duration) {
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String _sprintClock(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final tenths = duration.inMilliseconds.remainder(1000) ~/ 100;
  return '$minutes:$seconds.$tenths';
}

const TextStyle _emomActionStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
);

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
              const Text(
                'Connect a chest strap first to see heart rate during training.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onFind,
                child: const Text('Find a strap'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
