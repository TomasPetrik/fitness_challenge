import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/training_started_label.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/history_training_card.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_detail_view.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_work_editor.dart';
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

  Future<void> _sync() async {
    if (_syncing) {
      return;
    }
    setState(() => _syncing = true);
    try {
      final EntryRecord record = await ref.read(entryStoreProvider).load();
      final String? email = ref
          .read(accountControllerProvider)
          .asData
          ?.value
          ?.email;
      await syncTrainingHistoryWhenAllowed(
        record: record,
        signedInEmail: email,
        api: ref.read(fitnessApiProvider),
        local: ref.read(localTrainingHistoryRepositoryProvider),
        preferLightPull: false,
      );
      ref.invalidate(trainingHistoryProvider);
      ref.invalidate(trainingHistorySummariesProvider);
      ref.invalidate(trainingHistoryCardExtrasProvider);
      await ref.read(trainingHistoryProvider.future);
    } finally {
      if (mounted) {
        setState(() => _syncing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AsyncValue<List<TrainingSummary>> summaries = ref.watch(
      trainingHistorySummariesProvider,
    );
    final AsyncValue<Map<String, TrainingCardExtras>> extras = ref.watch(
      trainingHistoryCardExtrasProvider,
    );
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
      body: _historyBody(context, l10n, summaries, extras),
    );
  }

  Widget _historyBody(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<TrainingSummary>> summaries,
    AsyncValue<Map<String, TrainingCardExtras>> extras,
  ) {
    final List<TrainingSummary>? cached = summaries.value;
    final Map<String, TrainingCardExtras>? cardExtras = extras.value;
    if (cached != null && cardExtras != null) {
      return _historyList(context, l10n, cached, cardExtras);
    }
    if (summaries.hasError || extras.hasError) {
      return _RefreshableMessage(
        onRefresh: _sync,
        message: l10n.historyLoadFailed,
      );
    }
    return const Center(child: CircularProgressIndicator());
  }

  Widget _historyList(
    BuildContext context,
    AppLocalizations l10n,
    List<TrainingSummary> summaries,
    Map<String, TrainingCardExtras> extras,
  ) {
    if (summaries.isEmpty) {
      return _RefreshableMessage(onRefresh: _sync, message: l10n.historyEmpty);
    }
    return RefreshIndicator(
      onRefresh: _sync,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(0, 16, 0, 96),
        ),
        itemCount: summaries.length,
        itemBuilder: (BuildContext context, int index) {
          final TrainingSummary summary = summaries[index];
          final TrainingCardExtras? card = extras[summary.id];
          return HistoryTrainingCard(
            training: SavedTraining(
              id: summary.id,
              startedAt: summary.startedAt,
              endedAt: summary.endedAt,
              samples: card?.samples ?? const [],
              effortSpans: card?.effortSpans ?? const [],
              kind: summary.kind,
              cardioMode: summary.cardioMode,
            ),
            onTap: () => context.push('/history/${summary.id}'),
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
        darkTitle: saved == null
            ? l10n.appBarDetail
            : trainingDisplayName(saved),
        lightTitle: saved == null
            ? l10n.appBarDetail
            : trainingDisplayName(saved),
        subtitle: saved == null
            ? null
            : trainingStartedLabel(context, saved.startedAt),
        showCrest: false,
        showProfile: false,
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
          final canEditWork =
              saved.kind == TrainingKind.emom ||
              saved.kind == TrainingKind.strength;
          return TrainingDetailView(
            training: saved,
            footer: canEditWork ? TrainingWorkEditor(training: saved) : null,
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
  ref.invalidate(trainingHistorySummariesProvider);
  ref.invalidate(trainingHistoryCardExtrasProvider);
  ref.invalidate(savedTrainingProvider(training.id));
  if (context.mounted) {
    context.pop();
  }
}
