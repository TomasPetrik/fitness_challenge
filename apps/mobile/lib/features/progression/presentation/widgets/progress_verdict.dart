import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// How the last training stands against its plan, as a mark with words.
class ProgressVerdictLabel extends StatelessWidget {
  const ProgressVerdictLabel({
    required this.verdict,
    this.size = 12,
    super.key,
  });

  final ProgressVerdict verdict;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final (IconData icon, String label) = switch (verdict) {
      ProgressVerdict.below => (Icons.south_east, l10n.progressBelow),
      ProgressVerdict.within => (Icons.check, l10n.progressWithin),
      ProgressVerdict.above => (Icons.north_east, l10n.progressAbove),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: <Widget>[
        Icon(
          icon,
          size: size + 2,
          color: verdict == ProgressVerdict.below
              ? palette.rest
              : palette.zone2,
        ),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.body,
              fontSize: size,
              height: 4 / 3,
              color: palette.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
