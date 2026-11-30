import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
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
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: l10n.appBarHistory,
        lightTitle: l10n.appBarHistory,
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
            message: l10n.historyLoadFailed,
          );
        },
        data: (List<SavedTraining> trainings) {
          if (trainings.isEmpty && _syncing) {
            return const Center(child: CircularProgressIndicator());
          }
          if (trainings.isEmpty) {
            return _RefreshableMessage(
              onRefresh: _sync,
              message: l10n.historyEmpty,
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
                  title: Text(training.name),
                  subtitle: Text(
                    l10n.historyStats(
                      _clock(training.duration),
                      '${training.averageBpm ?? '--'}',
                      '${training.maxBpm ?? '--'}',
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
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(
        darkTitle: l10n.appBarDetail,
        lightTitle: l10n.appBarDetail,
        showCrest: false,
        actions: <Widget>[
          if (saved != null) ...<Widget>[
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => unawaited(_deleteTraining(context, ref, saved)),
            ),
            TrainingExportMenu(training: saved),
          ],
        ],
      ),
      body: training.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return Center(child: Text(l10n.trainingOpenFailed));
        },
        data: (SavedTraining? saved) {
          if (saved == null) {
            return Center(child: Text(l10n.trainingMissing));
          }
          return ListView(
            padding: glassContentPadding(context, const EdgeInsets.all(16)),
            children: <Widget>[
              Text(saved.name),
              Text(l10n.timeValue(_clock(saved.duration))),
              Text(
                l10n.averageMax(
                  '${saved.averageBpm ?? '--'}',
                  '${saved.maxBpm ?? '--'}',
                ),
              ),
              if (saved.hasExerciseReps) ...<Widget>[
                const SizedBox(height: 8),
                for (var index = 0; index < saved.exerciseReps.length; index++)
                  if (saved.exerciseReps[index] != null)
                    Text(
                      l10n.exerciseRepsLine(
                        index + 1,
                        saved.exerciseReps[index]!,
                      ),
                    ),
              ],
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
  SavedTraining training,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      final l10n = dialogContext.l10n;
      return AlertDialog(
        title: Text(l10n.deleteTraining),
        content: Text(l10n.deleteTrainingBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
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
  if (context.mounted) {
    context.pop();
  }
}

String _clock(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}
