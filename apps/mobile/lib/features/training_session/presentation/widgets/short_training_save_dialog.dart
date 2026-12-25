import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks whether a training shorter than its minimum should be kept.
///
/// [speedFitMinimum] is the minimum of a Speed Fit attempt. Other trainings
/// leave it out and the text names two minutes.
///
/// Returns true to save, false to delete, and null when [allowCancel] is set
/// and the athlete goes back to the session.
Future<bool?> showShortTrainingSaveDialog(
  BuildContext context, {
  bool allowCancel = false,
  Duration? speedFitMinimum,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: allowCancel,
    builder: (BuildContext context) {
      final l10n = context.l10n;
      return PopScope(
        canPop: allowCancel,
        child: AlertDialog(
          title: Text(l10n.shortTrainingSaveTitle),
          content: Text(
            speedFitMinimum == null
                ? l10n.shortTrainingSaveBody
                : l10n.shortTrainingSaveBodySpeedFit(speedFitMinimum.inSeconds),
          ),
          actions: <Widget>[
            if (allowCancel)
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.delete),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.shortTrainingSave),
            ),
          ],
        ),
      );
    },
  );
}
