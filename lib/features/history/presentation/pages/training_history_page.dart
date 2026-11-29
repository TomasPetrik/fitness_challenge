import 'dart:async';

import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TrainingHistoryPage extends ConsumerStatefulWidget {
  const TrainingHistoryPage({super.key});

  @override
  ConsumerState<TrainingHistoryPage> createState() =>
      _TrainingHistoryPageState();
}

class _TrainingHistoryPageState extends ConsumerState<TrainingHistoryPage> {
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_sync());
    });
  }

  Future<void> _sync() async {
    if (_syncing) {
      return;
    }
    setState(() => _syncing = true);
    try {
      await syncTrainingHistory(
        api: ref.read(fitnessApiProvider),
        local: ref.read(localTrainingHistoryRepositoryProvider),
      );
      ref.invalidate(trainingHistoryProvider);
    } finally {
      if (mounted) {
        setState(() => _syncing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(trainingHistoryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        bottom: _syncing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return _RefreshableMessage(
            onRefresh: _sync,
            message: 'History could not be loaded.',
          );
        },
        data: (List<SavedTraining> trainings) {
          if (trainings.isEmpty && _syncing) {
            return const Center(child: CircularProgressIndicator());
          }
          if (trainings.isEmpty) {
            return _RefreshableMessage(
              onRefresh: _sync,
              message: 'No saved trainings yet.',
            );
          }
          return RefreshIndicator(
            onRefresh: _sync,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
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
                  trailing: IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => unawaited(
                      _deleteTraining(context, ref, training, closePage: false),
                    ),
                  ),
                  onTap: () => context.push('/history/${training.id}'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _RefreshableMessage extends StatelessWidget {
  const _RefreshableMessage({required this.onRefresh, required this.message});

  final Future<void> Function() onRefresh;
  final String message;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: <Widget>[
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.6,
            child: Center(child: Text(message)),
          ),
        ],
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
          if (saved != null) ...<Widget>[
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => unawaited(
                _deleteTraining(context, ref, saved, closePage: true),
              ),
            ),
            TrainingExportMenu(training: saved),
          ],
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

Future<void> _deleteTraining(
  BuildContext context,
  WidgetRef ref,
  SavedTraining training, {
  required bool closePage,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Delete training'),
        content: const Text(
          'Remove this training from the phone? It stays on the server, '
          'marked as deleted on the device.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) {
    return;
  }
  await ref.read(trainingHistoryRepositoryProvider).delete(training.id);
  ref.invalidate(trainingHistoryProvider);
  ref.invalidate(savedTrainingProvider(training.id));
  if (closePage && context.mounted) {
    context.pop();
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
