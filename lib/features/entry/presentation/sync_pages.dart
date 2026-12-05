import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/standard_name.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileChoicePage extends ConsumerWidget {
  const ProfileChoicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final SyncPreview? preview = ref.watch(syncPreviewProvider);
    if (preview == null || preview.error || preview.phoneProfile == null) {
      return _waiting(
        context,
        l10n.foundProfileTitle,
        failed: preview?.error ?? false,
        onRetry: () => ref.read(entryFlowProvider).reconcile(),
      );
    }
    final MeasurementSystem units = ref.watch(measurementSystemProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.foundProfileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          Text(l10n.foundProfileBody),
          const SizedBox(height: 8),
          Text(l10n.profileChoiceNote),
          const SizedBox(height: 20),
          _ChoiceCard(
            title: l10n.useAccountSettings,
            detail: _profileLine(l10n, preview.accountProfile, units),
            filled: false,
            onPressed: () => ref
                .read(entryFlowProvider)
                .chooseProfile(ProfileChoice.account),
          ),
          const SizedBox(height: 12),
          _ChoiceCard(
            title: l10n.usePhoneSettings,
            detail: _profileLine(l10n, preview.phoneProfile, units),
            filled: false,
            onPressed: () =>
                ref.read(entryFlowProvider).chooseProfile(ProfileChoice.phone),
          ),
        ],
      ),
    );
  }
}

class HistoryChoicePage extends ConsumerWidget {
  const HistoryChoicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final SyncPreview? preview = ref.watch(syncPreviewProvider);
    if (preview == null || preview.error) {
      return _waiting(
        context,
        l10n.historyChoiceTitle,
        failed: preview?.error ?? false,
        onRetry: () => ref.read(entryFlowProvider).reconcile(),
      );
    }
    final HistoryPlan plan = preview.history;
    final List<SavedTraining> account = <SavedTraining>[
      ...plan.shared,
      ...plan.accountOnly,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyChoiceTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          _ChoiceCard(
            title: l10n.mergeHistory,
            detail: l10n.historyMergeBody,
            note: l10n.mergeRecommended,
            summary: _historyLine(context, <SavedTraining>[
              ...account,
              ...plan.phoneOnly,
            ]),
            filled: true,
            onPressed: () =>
                ref.read(entryFlowProvider).chooseHistory(HistoryChoice.merge),
          ),
          const SizedBox(height: 12),
          _ChoiceCard(
            title: l10n.useAccountHistory,
            detail: l10n.historyAccountBody,
            summary: _historyLine(context, account),
            filled: false,
            onPressed: () => ref
                .read(entryFlowProvider)
                .chooseHistory(HistoryChoice.account),
          ),
          const SizedBox(height: 12),
          _ChoiceCard(
            title: l10n.usePhoneHistory,
            detail: l10n.historyPhoneBody,
            summary: _historyLine(context, plan.phone),
            filled: false,
            onPressed: () => _confirmPhone(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmPhone(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = context.l10n;
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l10n.usePhoneHistory),
          content: Text(l10n.historyReplaceWarning),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.confirmHistory),
            ),
          ],
        );
      },
    );
    if (yes == true) {
      await ref.read(entryFlowProvider).chooseHistory(HistoryChoice.phone);
    }
  }
}

class SyncRetryPage extends ConsumerWidget {
  const SyncRetryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.couldNotSyncTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.couldNotSyncBody),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                unawaited(ref.read(entryFlowProvider).reconcile());
              },
              child: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _waiting(
  BuildContext context,
  String title, {
  required bool failed,
  required VoidCallback onRetry,
}) {
  final AppLocalizations l10n = context.l10n;
  return Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: failed
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(l10n.couldNotSyncBody),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
                ],
              ),
            )
          : const CircularProgressIndicator(),
    ),
  );
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.detail,
    required this.filled,
    required this.onPressed,
    this.summary,
    this.note,
  });

  final String title;
  final String detail;
  final String? summary;
  final String? note;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (note != null)
          Text(
            note!,
            style: text.labelLarge?.copyWith(
              color: AppPalette.of(context).amber,
            ),
          ),
        Text(title, style: text.titleMedium),
        const SizedBox(height: 8),
        Text(detail),
        if (summary != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(summary!, style: text.bodyMedium),
        ],
      ],
    );
    return filled
        ? FilledButton(
            onPressed: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: body,
            ),
          )
        : OutlinedButton(
            onPressed: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: body,
            ),
          );
  }
}

String _profileLine(
  AppLocalizations l10n,
  AthleteProfile? profile,
  MeasurementSystem units,
) {
  if (profile == null) {
    return l10n.noProfileYet;
  }
  final String sex = switch (profile.sex) {
    Sex.male => l10n.onboardingMale,
    Sex.female => l10n.onboardingFemale,
  };
  final String levels = profile.standards
      .map((TrainingStandard standard) => standardName(l10n, standard))
      .join(', ');
  final String weight = profile.weightKg == null
      ? ''
      : ' · ${BodyWeight.display(profile.weightKg!, units)} ${BodyWeight.unit(units)}';
  return '${profile.ageYears}$weight · $sex · $levels';
}

String _historyLine(BuildContext context, List<SavedTraining> rows) {
  final AppLocalizations l10n = context.l10n;
  if (rows.isEmpty) {
    return l10n.historySessions(0);
  }
  DateTime earliest = rows.first.startedAt;
  DateTime latest = rows.first.startedAt;
  for (final SavedTraining row in rows) {
    if (row.startedAt.isBefore(earliest)) {
      earliest = row.startedAt;
    }
    if (row.startedAt.isAfter(latest)) {
      latest = row.startedAt;
    }
  }
  final MaterialLocalizations dates = MaterialLocalizations.of(context);
  return l10n.historyRange(
    l10n.historySessions(rows.length),
    dates.formatShortDate(earliest.toLocal()),
    dates.formatShortDate(latest.toLocal()),
  );
}
