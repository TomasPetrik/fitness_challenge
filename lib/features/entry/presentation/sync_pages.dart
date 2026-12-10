import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/primary_cta.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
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

/// Inactive card stroke from the account-sync Stitch screen.
const Color _syncCardBorder = Color(0xFF232D42);

/// Tailwind slate on dark cards (`code.html` in account-sync pack).
const Color _syncBodyOnDark = Color(0xFFCBD5E1);
const Color _syncMetaOnDark = Color(0xFF94A3B8);
const Color _syncRadioOnDark = Color(0xFF64748B);

TextStyle _syncWght(TextStyle base, FontWeight weight) => appFontWght(base, weight);

TextStyle _syncPageTitleStyle(TextTheme text, AppPalette palette) {
  final Color ink = palette.brightness == Brightness.dark
      ? const Color(0xFFFFFFFF)
      : palette.onSurface;
  return _syncWght(
    text.headlineMedium!.copyWith(
      fontFamily: AppFonts.display,
      fontSize: 26,
      height: 1.15,
      letterSpacing: 26 * 0.02,
      color: ink,
    ),
    FontWeight.w700,
  );
}

TextStyle _syncOptionTitleStyle(TextTheme text) {
  return _syncWght(
    text.headlineSmall!.copyWith(
      fontFamily: AppFonts.display,
      fontSize: 20,
      height: 1.2,
      letterSpacing: 20 * 0.02,
    ),
    FontWeight.w700,
  );
}

TextStyle _syncBodyStyle(TextTheme text, FontWeight weight, Color color) {
  return _syncWght(
    text.bodyMedium!.copyWith(
      fontFamily: AppFonts.body,
      fontSize: 14,
      height: 1.5,
      color: color,
    ),
    weight,
  );
}

TextStyle _syncMetaStyle(TextTheme text, FontWeight weight, Color color) {
  return _syncWght(
    text.bodySmall!.copyWith(
      fontFamily: AppFonts.body,
      fontSize: 13,
      height: 18 / 13,
      color: color,
    ),
    weight,
  );
}

class _SyncOptionInk {
  const _SyncOptionInk({
    required this.title,
    required this.body,
    required this.summary,
    required this.bodyWeight,
    required this.summaryWeight,
    required this.radioBorder,
  });

  factory _SyncOptionInk.stitch(AppPalette palette, {required bool selected}) {
    if (palette.brightness == Brightness.dark) {
      if (selected) {
        final Color ink = palette.canvas;
        return _SyncOptionInk(
          title: ink,
          body: ink.withValues(alpha: 0.9),
          summary: ink.withValues(alpha: 0.75),
          bodyWeight: FontWeight.w600,
          summaryWeight: FontWeight.w600,
          radioBorder: ink,
        );
      }
      return const _SyncOptionInk(
        title: Color(0xFFFFFFFF),
        body: _syncBodyOnDark,
        summary: _syncMetaOnDark,
        bodyWeight: FontWeight.w500,
        summaryWeight: FontWeight.w600,
        radioBorder: _syncRadioOnDark,
      );
    }
    if (selected) {
      return _SyncOptionInk(
        title: palette.onAmber,
        body: palette.onAmber.withValues(alpha: 0.92),
        summary: palette.onAmber.withValues(alpha: 0.78),
        bodyWeight: FontWeight.w600,
        summaryWeight: FontWeight.w600,
        radioBorder: palette.onAmber,
      );
    }
    return _SyncOptionInk(
      title: palette.onSurface,
      body: palette.onSurface,
      summary: palette.onSurfaceVariant,
      bodyWeight: FontWeight.w500,
      summaryWeight: FontWeight.w600,
      radioBorder: palette.outline,
    );
  }

  final Color title;
  final Color body;
  final Color summary;
  final FontWeight bodyWeight;
  final FontWeight summaryWeight;
  final Color radioBorder;
}

class ProfileChoicePage extends ConsumerStatefulWidget {
  const ProfileChoicePage({super.key});

  @override
  ConsumerState<ProfileChoicePage> createState() => _ProfileChoicePageState();
}

class _ProfileChoicePageState extends ConsumerState<ProfileChoicePage> {
  ProfileChoice _selected = ProfileChoice.account;
  var _busy = false;

  @override
  Widget build(BuildContext context) {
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
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle intro = _syncBodyStyle(
      text,
      FontWeight.w500,
      palette.brightness == Brightness.dark
          ? _syncBodyOnDark
          : palette.onSurface,
    );
    final TextStyle note = _syncMetaStyle(
      text,
      FontWeight.w600,
      palette.brightness == Brightness.dark
          ? _syncMetaOnDark
          : palette.onSurfaceVariant,
    );
    final TextStyle optionTitle = _syncOptionTitleStyle(text);
    return Scaffold(
      backgroundColor: palette.shell,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                children: <Widget>[
                  Text(
                    l10n.foundProfileTitle.toUpperCase(),
                    style: _syncPageTitleStyle(text, palette),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.foundProfileBody, style: intro),
                  const SizedBox(height: 8),
                  Text(l10n.profileChoiceNote, style: note),
                  const SizedBox(height: 24),
                  _SyncOptionCard(
                    title: l10n.useAccountSettings,
                    summary: _profileLine(l10n, preview.accountProfile, units),
                    selected: _selected == ProfileChoice.account,
                    titleStyle: optionTitle,
                    onTap: () =>
                        setState(() => _selected = ProfileChoice.account),
                  ),
                  const SizedBox(height: 14),
                  _SyncOptionCard(
                    title: l10n.usePhoneSettings,
                    summary: _profileLine(l10n, preview.phoneProfile, units),
                    selected: _selected == ProfileChoice.phone,
                    titleStyle: optionTitle,
                    onTap: () =>
                        setState(() => _selected = ProfileChoice.phone),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: PrimaryCtaButton(
                label: l10n.continueLabel,
                busy: _busy,
                onPressed: _confirmProfile,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmProfile() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(entryFlowProvider).chooseProfile(_selected);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }
}

class HistoryChoicePage extends ConsumerStatefulWidget {
  const HistoryChoicePage({super.key});

  @override
  ConsumerState<HistoryChoicePage> createState() => _HistoryChoicePageState();
}

class _HistoryChoicePageState extends ConsumerState<HistoryChoicePage> {
  HistoryChoice _selected = HistoryChoice.merge;
  var _busy = false;

  @override
  Widget build(BuildContext context) {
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
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle optionTitle = _syncOptionTitleStyle(text);
    return Scaffold(
      backgroundColor: palette.shell,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                children: <Widget>[
                  Text(
                    l10n.historyChoiceTitle.toUpperCase(),
                    style: _syncPageTitleStyle(text, palette),
                  ),
                  const SizedBox(height: 24),
                  _SyncOptionCard(
                    title: l10n.mergeHistory,
                    body: l10n.historyMergeBody,
                    summary: _historyLine(context, plan.mergedPreview),
                    selected: _selected == HistoryChoice.merge,
                    titleStyle: optionTitle,
                    onTap: () =>
                        setState(() => _selected = HistoryChoice.merge),
                  ),
                  const SizedBox(height: 14),
                  _SyncOptionCard(
                    title: l10n.useAccountHistory,
                    body: l10n.historyAccountBody,
                    summary: _historyLine(context, account),
                    selected: _selected == HistoryChoice.account,
                    titleStyle: optionTitle,
                    onTap: () =>
                        setState(() => _selected = HistoryChoice.account),
                  ),
                  const SizedBox(height: 14),
                  _SyncOptionCard(
                    title: l10n.usePhoneHistory,
                    body: l10n.historyPhoneBody,
                    summary: _historyLine(context, plan.phone),
                    selected: _selected == HistoryChoice.phone,
                    titleStyle: optionTitle,
                    onTap: () =>
                        setState(() => _selected = HistoryChoice.phone),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: PrimaryCtaButton(
                label: l10n.continueLabel,
                busy: _busy,
                onPressed: _confirmHistory,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmHistory() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      if (_selected == HistoryChoice.phone) {
        await _confirmPhone(context, ref);
        return;
      }
      await ref.read(entryFlowProvider).chooseHistory(_selected);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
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

class _SyncOptionCard extends StatelessWidget {
  const _SyncOptionCard({
    required this.title,
    required this.summary,
    required this.selected,
    required this.titleStyle,
    required this.onTap,
    this.body,
  });

  final String title;
  final String? body;
  final String summary;
  final bool selected;
  final TextStyle titleStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final _SyncOptionInk ink = _SyncOptionInk.stitch(
      palette,
      selected: selected,
    );
    final BoxDecoration decoration = selected
        ? BoxDecoration(
            color: palette.amber,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            border: Border.all(color: palette.amber, width: 2),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: palette.amber.withValues(alpha: 0.1),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          )
        : BoxDecoration(
            color: palette.surfaceLow,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            border: Border.all(color: _syncCardBorder),
          );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: const Color(0x00000000),
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          child: Ink(
            decoration: decoration,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title.toUpperCase(),
                          style: titleStyle.copyWith(color: ink.title),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _SyncOptionIndicator(
                        selected: selected,
                        radioBorder: ink.radioBorder,
                      ),
                    ],
                  ),
                  if (body != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      body!,
                      style: _syncBodyStyle(text, ink.bodyWeight, ink.body),
                    ),
                  ],
                  SizedBox(height: body != null ? 14 : 8),
                  Text(
                    summary,
                    style: _syncMetaStyle(text, ink.summaryWeight, ink.summary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SyncOptionIndicator extends StatelessWidget {
  const _SyncOptionIndicator({
    required this.selected,
    required this.radioBorder,
  });

  final bool selected;
  final Color radioBorder;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    if (selected) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: palette.canvas,
          border: Border.all(color: palette.canvas, width: 2),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.check, size: 12, color: palette.amber),
      );
    }
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: radioBorder, width: 2),
      ),
    );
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
            PrimaryCtaButton(
              onPressed: () {
                unawaited(ref.read(entryFlowProvider).reconcile());
              },
              label: l10n.tryAgain,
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
                  FilledButton(
                    onPressed: onRetry,
                    child: Text(l10n.tryAgain),
                  ),
                ],
              ),
            )
          : const CircularProgressIndicator(),
    ),
  );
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
