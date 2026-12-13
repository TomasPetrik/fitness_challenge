import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks whether a training shorter than two minutes should be kept.
///
/// Returns true to save, false to delete, and null when [allowCancel] is set
/// and the athlete goes back to the session.
Future<bool?> showShortTrainingSaveDialog(
  BuildContext context, {
  bool allowCancel = false,
  bool speedFit = false,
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
            speedFit
                ? l10n.shortTrainingSaveBodySpeedFit
                : l10n.shortTrainingSaveBody,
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
