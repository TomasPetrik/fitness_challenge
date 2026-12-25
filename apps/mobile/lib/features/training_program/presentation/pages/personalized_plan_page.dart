import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_calculator.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Turns test results into a personalized plan. The theory
/// behind it is read separately on the Program tab.
class PersonalizedPlanPage extends StatelessWidget {
  const PersonalizedPlanPage({super.key});

  static const String path = '/personalized-plan';

  @override
  Widget build(BuildContext context) {
    final String title = context.l10n.personalizedPlanTitle;
    // The body stays below the bar, so a focused field never scrolls under it.
    return Scaffold(
      appBar: GlassAppBar.page(
        darkTitle: title.toUpperCase(),
        lightTitle: title,
        showCrest: false,
        showProfile: false,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: const SafeArea(top: false, child: ProgramCalculator()),
      ),
    );
  }
}
