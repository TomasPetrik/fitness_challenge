import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/current_heart_rate.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TrainingSessionPage extends ConsumerWidget {
  const TrainingSessionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        unawaited(ref.read(trainingSessionProvider.notifier).stop());
      }
    });
    return Scaffold(
      appBar: AppBar(
        title: const Text('Training'),
        actions: <Widget>[
          if (finished != null)
            TrainingExportMenu(
              training: SavedTraining.recorded(
                startedAt: finished.startedAt,
                endedAt: finished.endedAt,
                samples: finished.samples,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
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
                onPressed: () => _startOrPause(ref),
                child: Text(timer.running ? 'Pause' : 'Start'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => unawaited(_confirmReset(context, ref)),
                child: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TimerSpanStepper(
            label: 'Work',
            value: timer.work,
            enabled: timer.canEdit,
            onChanged: ref.read(advancedTimerProvider.notifier).setWork,
          ),
          TimerSpanStepper(
            label: 'Rest',
            value: timer.rest,
            enabled: timer.canEdit,
            onChanged: ref.read(advancedTimerProvider.notifier).setRest,
          ),
          TimerRoundStepper(
            rounds: timer.rounds,
            enabled: timer.canEdit,
            onChanged: ref.read(advancedTimerProvider.notifier).setRounds,
          ),
          const SizedBox(height: 16),
          if (heart is HeartRateMonitorLive)
            _LiveHeartRate(state: heart)
          else
            _ConnectStrap(onFind: () => context.push('/heart-rate/devices')),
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

  void _startOrPause(WidgetRef ref) {
    final timer = ref.read(advancedTimerProvider);
    final timerNotifier = ref.read(advancedTimerProvider.notifier);
    if (timer.running) {
      timerNotifier.pause();
      return;
    }
    if (timer.canEdit && timer.mode != AdvancedTimerMode.interval) {
      timerNotifier.setMode(AdvancedTimerMode.interval);
    }
    timerNotifier.start();
    if (ref.read(trainingSessionProvider) is! TrainingSessionRecording) {
      ref.read(trainingSessionProvider.notifier).start();
    }
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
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
      ref.read(advancedTimerProvider.notifier).reset();
      if (ref.read(trainingSessionProvider) is TrainingSessionRecording) {
        await ref.read(trainingSessionProvider.notifier).stop();
      }
    }
  }
}

class _LiveHeartRate extends ConsumerWidget {
  const _LiveHeartRate({required this.state});

  final HeartRateMonitorLive state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        CurrentHeartRate(bpm: state.session.latest?.bpm),
        HeartRateChart(
          samples: state.session.chartSamples,
          zones: ref.watch(heartRateZonesProvider),
          startedAt: state.connectedAt,
        ),
      ],
    );
  }
}

class _ConnectStrap extends StatelessWidget {
  const _ConnectStrap({required this.onFind});

  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Connect a chest strap first to see heart rate during training.',
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: onFind, child: const Text('Find a strap')),
      ],
    );
  }
}
