import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks before a training is deleted. [attempt] names the only Speed Fit
/// attempt that goes when the training has more of them.
Future<bool> confirmDeleteTraining(
  BuildContext context, {
  ({int number, int total})? attempt,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      final AppLocalizations l10n = dialogContext.l10n;
      return AlertDialog(
        title: Text(
          attempt == null
              ? l10n.deleteTraining
              : l10n.speedFitDeleteAttempt(attempt.number, attempt.total),
        ),
        content: Text(
          attempt == null
              ? l10n.deleteTrainingBody
              : l10n.speedFitDeleteAttemptBody,
        ),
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
  return confirmed ?? false;
}
