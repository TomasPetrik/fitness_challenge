import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/app/widgets/refreshable_message.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/progression/data/progress_layout_store.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/presentation/pages/progress_detail_page.dart';
import 'package:fitness_challenge/features/progression/presentation/progress_text.dart';
import 'package:fitness_challenge/features/progression/presentation/widgets/progress_overview.dart';
import 'package:fitness_challenge/features/progression/progression_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgressionPage extends ConsumerStatefulWidget {
  const ProgressionPage({super.key});

  @override
  ConsumerState<ProgressionPage> createState() => _ProgressionPageState();
}

class _ProgressionPageState extends ConsumerState<ProgressionPage> {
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
      await ref.read(trainingHistoryProvider.future);
    } finally {
      if (mounted) {
        setState(() => _syncing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<SavedTraining>> history = ref.watch(
      trainingHistoryProvider,
    );
    final ProgressLayout layout = ref.watch(progressLayoutProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: l10n.appBarProgression,
        lightTitle: l10n.appBarProgression,
        actions: <Widget>[
          if (!ref.watch(trainingProgressProvider).isEmpty)
            IconButton(
              tooltip: layout == ProgressLayout.list
                  ? l10n.progressLayoutGrid
                  : l10n.progressLayoutList,
              onPressed: ref.read(progressLayoutProvider.notifier).toggle,
              icon: Icon(
                layout == ProgressLayout.list
                    ? Icons.grid_view_outlined
                    : Icons.view_list_outlined,
              ),
            ),
        ],
        bottom: _syncing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: _progressBody(context, l10n, history),
    );
  }

  Widget _progressBody(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<SavedTraining>> history,
  ) {
    final List<SavedTraining>? cached = history.value;
    if (cached != null) {
      return _progressionList(context, l10n, cached);
    }
    return history.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) {
        return RefreshableMessage(onRefresh: _sync, message: l10n.historyLoadFailed);
      },
      data: (List<SavedTraining> trainings) =>
          _progressionList(context, l10n, trainings),
    );
  }

  Widget _progressionList(
    BuildContext context,
    AppLocalizations l10n,
    List<SavedTraining> trainings,
  ) {
    return ProgressionBody(
      progress: ref.watch(trainingProgressProvider),
      layout: ref.watch(progressLayoutProvider),
      units: ref.watch(measurementSystemProvider),
      onRefresh: _sync,
    );
  }
}

/// The week of the program and the lines of the finished trainings.
class ProgressionBody extends StatelessWidget {
  const ProgressionBody({
    required this.progress,
    required this.units,
    required this.onRefresh,
    this.layout = ProgressLayout.list,
    super.key,
  });

  final TrainingProgress progress;
  final ProgressLayout layout;
  final MeasurementSystem units;
  final Future<void> Function() onRefresh;

  void _open(BuildContext context, ProgressMetric metric) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => ProgressDetailPage(opened: metric),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (progress.isEmpty) {
      return RefreshableMessage(
        onRefresh: onRefresh,
        message: context.l10n.progressionEmpty,
      );
    }
    final ProgressText text = ProgressText(context, units);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: glassContentPadding(
          context,
          const EdgeInsets.only(bottom: 24),
        ),
        children: <Widget>[
          ProgressSummary(progress: progress, text: text),
          for (final ProgressGroup group in ProgressGroup.of(
            progress,
            layout,
            text,
          ))
            ProgressGroupView(
              group: group,
              layout: layout,
              text: text,
              onOpen: (ProgressMetric metric) => _open(context, metric),
            ),
        ],
      ),
    );
  }
}
