import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/presentation/training_started_label.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_detail_view.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/timer/data/training_runtime.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Summary shown the moment a training ends.
///
/// The body is the history detail. The bar names the training.
class TrainingEndScreen extends StatefulWidget {
  const TrainingEndScreen({
    required this.training,
    this.footer,
    this.bottomBar,
    this.onBack,
    this.onDelete,
    super.key,
  });

  final SavedTraining training;
  final Widget? footer;

  /// Stays below the scrolling summary.
  final Widget? bottomBar;
  final VoidCallback? onBack;

  /// Runs after the athlete confirms that this training should be deleted.
  final Future<void> Function()? onDelete;

  @override
  State<TrainingEndScreen> createState() => _TrainingEndScreenState();
}

class _TrainingEndScreenState extends State<TrainingEndScreen> {
  @override
  void initState() {
    super.initState();
    // The summary is a reading screen. The phone may dim again.
    unawaited(TrainingRuntime.instance.stop());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppPalette.of(context).canvas,
      appBar: GlassAppBar.page(
        darkTitle: trainingDisplayName(widget.training),
        lightTitle: trainingDisplayName(widget.training),
        subtitle: trainingStartedLabel(context, widget.training.startedAt),
        showCrest: false,
        showProfile: false,
        onBack: widget.onBack,
        actions: <Widget>[
          IconButton(
            tooltip: context.l10n.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => unawaited(_confirmDelete(context)),
          ),
          TrainingExportMenu(training: widget.training),
        ],
      ),
      body: TrainingDetailView(
        training: widget.training,
        footer: widget.footer,
      ),
      bottomNavigationBar: widget.bottomBar,
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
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
    if (confirmed != true) {
      return;
    }
    await widget.onDelete?.call();
  }
}
