import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/presentation/training_name.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Tells the athlete that an interrupted training was saved automatically.
Future<void> showInterruptedTrainingSheet(
  BuildContext context, {
  required SavedTraining training,
}) {
  final AppPalette palette = AppPalette.of(context);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: palette.surfaceLow,
    builder: (BuildContext sheetContext) {
      final AppLocalizations l10n = sheetContext.l10n;
      final double bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
      final bool night =
          AppPalette.of(sheetContext).brightness == Brightness.dark;
      final Color accent = protocolMarkColor(
        training.kind,
        AppPalette.of(sheetContext),
      );
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.interruptedTrainingTitle,
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: night ? 0.14 : 0.08),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: accent.withValues(alpha: night ? 0.45 : 0.3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  child: Text(
                    trainingDisplayName(context.l10n, training).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 11,
                      height: 14 / 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: accent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.interruptedTrainingBody),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: Text(l10n.interruptedTrainingClose),
            ),
          ],
        ),
      );
    },
  );
}
