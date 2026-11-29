import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TrainingSessionPage extends ConsumerWidget {
  const TrainingSessionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(trainingSessionProvider);
    final recording = session is TrainingSessionRecording;
    final finished = session is TrainingSessionFinished ? session : null;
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
          Row(
            children: <Widget>[
              FilledButton(
                onPressed: recording
                    ? null
                    : () => ref.read(trainingSessionProvider.notifier).start(),
                child: const Text('Start'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: recording ? () => _confirmStop(context, ref) : null,
                child: const Text('Stop'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(_statusText(session)),
          if (session is TrainingSessionFinished) ...<Widget>[
            const SizedBox(height: 12),
            Text('Time ${_clock(session.duration)}'),
            const SizedBox(height: 12),
            TrainingSummaryChart(
              samples: session.samples,
              zones: ref.watch(heartRateZonesProvider),
              startedAt: session.startedAt,
              endedAt: session.endedAt,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmStop(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('End training?'),
          content: const Text(
            'Recording stops and the session chart is shown.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Stop'),
            ),
          ],
        );
      },
    );
    if ((confirmed ?? false) && context.mounted) {
      await ref.read(trainingSessionProvider.notifier).stop();
    }
  }
}

String _statusText(TrainingSessionState session) {
  return switch (session) {
    TrainingSessionIdle() => 'Press Start to begin recording.',
    TrainingSessionRecording(:final samples) =>
      'Recording. ${samples.length} samples.',
    TrainingSessionFinished() => 'Training finished.',
  };
}

String _clock(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}
