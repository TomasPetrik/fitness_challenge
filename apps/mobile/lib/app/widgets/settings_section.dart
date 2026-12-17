import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/standard_name.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Space between a section bar and the content that sits before the next bar.
const settingsSectionGap = 20.0;

const settingsRowInset = EdgeInsets.symmetric(horizontal: 16);

/// Uppercase section header used on Settings and My account.
class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: settingsSectionGap),
      child: ColoredBox(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Text(
            label.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// One-line athlete summary for profile rows.
String athleteProfileSummaryLine(
  AppLocalizations l10n,
  AthleteProfile profile,
  MeasurementSystem units,
) {
  final String sex = switch (profile.sex) {
    Sex.male => l10n.onboardingMale,
    Sex.female => l10n.onboardingFemale,
  };
  final String levels = profile.standards
      .map((standard) => standardName(l10n, standard))
      .join(', ');
  final String weight = profile.weightKg == null
      ? ''
      : ' · ${BodyWeight.display(profile.weightKg!, units)} ${BodyWeight.unit(units)}';
  return '${profile.ageYears}$weight · $sex · $levels';
}

Widget settingsChevron(BuildContext context) {
  return Icon(Icons.chevron_right, color: AppPalette.of(context).gold);
}