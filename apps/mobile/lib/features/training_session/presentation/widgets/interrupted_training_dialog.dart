import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Asks whether an unfinished training should be kept.
///
/// Returns true to save and false to discard.
Future<bool> showInterruptedTrainingDialog(BuildContext context) async {
  final bool? save = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;
      return PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(l10n.interruptedTrainingTitle),
          content: Text(l10n.interruptedTrainingBody),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.interruptedTrainingDiscard),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.interruptedTrainingSave),
            ),
          ],
        ),
      );
    },
  );
  return save ?? false;
}
