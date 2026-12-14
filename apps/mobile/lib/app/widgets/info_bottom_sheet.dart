import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Jednoduchý informačný bottom sheet (nadpis, text, jedno tlačidlo).
Future<void> showInfoBottomSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String actionLabel,
}) {
  final AppPalette palette = AppPalette.of(context);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: palette.surfaceLow,
    builder: (BuildContext sheetContext) {
      final double bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(message),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: Text(actionLabel),
            ),
          ],
        ),
      );
    },
  );
}