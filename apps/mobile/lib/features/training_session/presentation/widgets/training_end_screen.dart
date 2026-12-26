import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/presentation/confirm_delete_training.dart';
import 'package:fitness_challenge/features/history/presentation/training_name.dart';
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
    this.earlierAttempts = const <SavedTraining>[],
    this.footer,
    this.bottomBar,
    this.onBack,
    this.onDelete,
    this.onDeleteEarlier,
    super.key,
  });

  final SavedTraining training;

  /// Speed Fit attempts of the same day before [training], oldest first.
  final List<SavedTraining> earlierAttempts;
  final Widget? footer;

  /// Stays below the scrolling summary.
  final Widget? bottomBar;
  final VoidCallback? onBack;

  /// Runs after the athlete confirms that this training should be deleted.
  final Future<void> Function()? onDelete;

  /// The same for one of the [earlierAttempts]. The summary stays open.
  final Future<void> Function(SavedTraining attempt)? onDeleteEarlier;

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

  /// The attempt the chart is turned to. Null means the finished training.
  String? _shownId;

  List<SavedTraining> get _attempts => <SavedTraining>[
    ...widget.earlierAttempts,
    widget.training,
  ];

  @override
  Widget build(BuildContext context) {
    final SavedTraining shown = _attempts.firstWhere(
      (SavedTraining attempt) => attempt.id == _shownId,
      orElse: () => widget.training,
    );
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppPalette.of(context).canvas,
      appBar: GlassAppBar.page(
        darkTitle: trainingDisplayName(context.l10n, shown),
        lightTitle: trainingDisplayName(context.l10n, shown),
        subtitle: trainingStartedLabel(context, shown.startedAt),
        showCrest: false,
        showProfile: false,
        onBack: widget.onBack,
        actions: <Widget>[
          IconButton(
            tooltip: context.l10n.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => unawaited(_confirmDelete(shown)),
          ),
          TrainingExportMenu(training: shown),
        ],
      ),
      body: TrainingDetailView(
        training: shown,
        attempts: _attempts,
        onAttempt: (SavedTraining attempt) =>
            setState(() => _shownId = attempt.id),
        footer: widget.footer,
      ),
      bottomNavigationBar: widget.bottomBar,
    );
  }

  Future<void> _confirmDelete(SavedTraining shown) async {
    final List<SavedTraining> attempts = _attempts;
    final bool confirmed = await confirmDeleteTraining(
      context,
      attempt: attempts.length > 1
          ? (number: attempts.indexOf(shown) + 1, total: attempts.length)
          : null,
    );
    if (!confirmed) {
      return;
    }
    if (shown.id == widget.training.id) {
      await widget.onDelete?.call();
    } else {
      await widget.onDeleteEarlier?.call(shown);
    }
  }
}
