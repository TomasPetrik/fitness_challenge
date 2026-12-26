import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/widgets/refreshable_message.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/confirm_delete_training.dart';
import 'package:fitness_challenge/features/history/presentation/training_name.dart';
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
      return RefreshableMessage(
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
      return RefreshableMessage(onRefresh: _sync, message: l10n.historyEmpty);
    }
    final List<List<TrainingSummary>> rows = historyRows(summaries);
    return RefreshIndicator(
      onRefresh: _sync,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(0, 16, 0, 96),
        ),
        itemCount: rows.length,
        itemBuilder: (BuildContext context, int index) {
          final List<SavedTraining> parts = <SavedTraining>[
            for (final TrainingSummary summary in rows[index])
              _cardTraining(summary, extras[summary.id]),
          ];
          final SavedTraining first = parts.first;
          return HistoryTrainingCard(
            training: first,
            attempts: first.kind == TrainingKind.speedFit
                ? parts
                : const <SavedTraining>[],
            onTap: () => context.push('/history/${first.id}'),
          );
        },
      ),
    );
  }
}

SavedTraining _cardTraining(
  TrainingSummary summary,
  TrainingCardExtras? extras,
) {
  return SavedTraining(
    id: summary.id,
    startedAt: summary.startedAt,
    endedAt: summary.endedAt,
    samples: extras?.samples ?? const [],
    effortSpans: extras?.effortSpans ?? const [],
    kind: summary.kind,
    cardioMode: summary.cardioMode,
  );
}

/// One training, or the Speed Fit attempts of a day opened on [id].
class TrainingHistoryDetailPage extends ConsumerStatefulWidget {
  const TrainingHistoryDetailPage({required this.id, super.key});

  final String id;

  @override
  ConsumerState<TrainingHistoryDetailPage> createState() =>
      _TrainingHistoryDetailPageState();
}

class _TrainingHistoryDetailPageState
    extends ConsumerState<TrainingHistoryDetailPage> {
  /// The Speed Fit attempt the chart is turned to.
  late String _shownId = widget.id;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<SavedTraining?> opened = ref.watch(
      savedTrainingProvider(widget.id),
    );
    final SavedTraining? first = opened.value;
    final AsyncValue<List<SavedTraining>>? stored =
        first?.kind == TrainingKind.speedFit
        ? ref.watch(speedFitAttemptsProvider(trainingDay(first!.startedAt)))
        : null;
    // Wait for the other attempts, so the chart does not change under a finger.
    final bool waiting = stored != null && stored.isLoading && !stored.hasValue;
    final List<SavedTraining> attempts =
        stored?.value ?? const <SavedTraining>[];
    final SavedTraining? saved = waiting
        ? null
        : attempts.isEmpty
        ? first
        : attempts.firstWhere(
            (SavedTraining attempt) => attempt.id == _shownId,
            orElse: () => attempts.last,
          );
    final l10n = context.l10n;
    final String title = saved == null
        ? l10n.appBarDetail
        : trainingDisplayName(l10n, saved);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(
        darkTitle: title,
        lightTitle: title,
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
              onPressed: () => unawaited(_delete(saved, attempts)),
            ),
            TrainingExportMenu(training: saved),
          ],
        ],
      ),
      body: opened.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) {
          return Center(child: Text(l10n.trainingOpenFailed));
        },
        data: (SavedTraining? training) {
          if (training == null) {
            return Center(child: Text(l10n.trainingMissing));
          }
          if (saved == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final canEditWork =
              saved.kind != TrainingKind.cardio &&
              saved.kind != TrainingKind.lightCardio;
          return TrainingDetailView(
            training: saved,
            attempts: attempts,
            onAttempt: (SavedTraining attempt) =>
                setState(() => _shownId = attempt.id),
            footer: canEditWork ? TrainingWorkEditor(training: saved) : null,
          );
        },
      ),
    );
  }

  Future<void> _delete(
    SavedTraining training,
    List<SavedTraining> attempts,
  ) async {
    final bool oneOfMore = attempts.length > 1;
    final bool confirmed = await confirmDeleteTraining(
      context,
      attempt: oneOfMore
          ? (number: attempts.indexOf(training) + 1, total: attempts.length)
          : null,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await ref.read(trainingHistoryRepositoryProvider).delete(training.id);
    if (!mounted) {
      return;
    }
    ref.invalidate(trainingHistoryProvider);
    ref.invalidate(trainingHistorySummariesProvider);
    ref.invalidate(trainingHistoryCardExtrasProvider);
    if (oneOfMore) {
      // The other attempts stay open. The training this page was opened with
      // still names their day, even when it is the deleted one.
      return;
    }
    ref.invalidate(savedTrainingProvider(training.id));
    context.pop();
  }
}
