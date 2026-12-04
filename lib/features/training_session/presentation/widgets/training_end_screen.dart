import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_detail_view.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:flutter/material.dart';

/// Summary shown the moment a training ends.
///
/// The body is the history detail. The bar names the training.
class TrainingEndScreen extends StatelessWidget {
  const TrainingEndScreen({
    required this.training,
    this.footer,
    this.onBack,
    super.key,
  });

  final SavedTraining training;
  final Widget? footer;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppPalette.of(context).canvas,
      appBar: GlassAppBar.page(
        darkTitle: training.name,
        lightTitle: training.name,
        subtitle: trainingStartedLabel(context, training.startedAt),
        showCrest: false,
        showProfile: false,
        onBack: onBack,
        actions: <Widget>[TrainingExportMenu(training: training)],
      ),
      body: TrainingDetailView(training: training, footer: footer),
    );
  }
}
