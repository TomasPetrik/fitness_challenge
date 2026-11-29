import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TrainingHistoryPage extends ConsumerWidget {
  const TrainingHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(trainingHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return const Center(child: Text('History could not be loaded.'));
        },
        data: (List<SavedTraining> trainings) {
          if (trainings.isEmpty) {
            return const Center(child: Text('No saved trainings yet.'));
          }
          return ListView.builder(
            itemCount: trainings.length,
            itemBuilder: (BuildContext context, int index) {
              final training = trainings[index];
              return ListTile(
                title: Text(_when(training.startedAt.toLocal())),
                subtitle: Text(
                  '${_clock(training.duration)} · '
                  'avg ${training.averageBpm ?? '--'} · '
                  'max ${training.maxBpm ?? '--'}',
                ),
                onTap: () => context.push('/history/${training.id}'),
              );
            },
          );
        },
      ),
    );
  }
}

class TrainingHistoryDetailPage extends ConsumerWidget {
  const TrainingHistoryDetailPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final training = ref.watch(savedTrainingProvider(id));
    final saved = training.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Training overview'),
        actions: <Widget>[
          if (saved != null) TrainingExportMenu(training: saved),
        ],
      ),
      body: training.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return const Center(
            child: Text('This training could not be opened.'),
          );
        },
        data: (SavedTraining? saved) {
          if (saved == null) {
            return const Center(
              child: Text('This training is not in history.'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Text(_when(saved.startedAt.toLocal())),
              Text('Time ${_clock(saved.duration)}'),
              Text(
                'Average ${saved.averageBpm ?? '--'} · '
                'max ${saved.maxBpm ?? '--'}',
              ),
              const SizedBox(height: 12),
              TrainingSummaryChart(
                samples: saved.samples,
                zones: ref.watch(heartRateZonesProvider),
                startedAt: saved.startedAt,
                endedAt: saved.endedAt,
              ),
            ],
          );
        },
      ),
    );
  }
}

String _when(DateTime time) {
  final month = time.month.toString().padLeft(2, '0');
  final day = time.day.toString().padLeft(2, '0');
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '${time.year}-$month-$day $hour:$minute';
}

String _clock(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}
