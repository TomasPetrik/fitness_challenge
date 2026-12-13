import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/standards/presentation/pages/standards_page.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Pushed from the training program tab — same content as the legacy Exercises tab.
class StandardsReferencePage extends StatelessWidget {
  const StandardsReferencePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(
        darkTitle: l10n.appBarStandards,
        lightTitle: l10n.appBarStandards,
        showCrest: false,
        showProfile: false,
      ),
      body: const StandardsExerciseList(),
    );
  }
}