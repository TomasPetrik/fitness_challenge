import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Deadlift or squat as the third lift of a strength session.
class ThirdLiftChoice extends StatelessWidget {
  const ThirdLiftChoice({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  static const List<StandardMove> lifts = <StandardMove>[
    StandardMove.strengthDeadlift,
    StandardMove.strengthSquat,
  ];

  /// Null when the session does not say which one it was.
  final StandardMove? selected;
  final ValueChanged<StandardMove> onSelected;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: <Widget>[
          for (final StandardMove move in lifts)
            Expanded(
              child: _LiftChoice(
                label: standardMoveTitle(context.l10n, move),
                isSelected: move == selected,
                onTap: () => onSelected(move),
              ),
            ),
        ],
      ),
    );
  }
}

class _LiftChoice extends StatelessWidget {
  const _LiftChoice({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color mark = protocolMarkColor(TrainingKind.strength, palette);
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? mark.withValues(alpha: 0.16) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isSelected ? mark : palette.outlineVariant,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? palette.onSurface
                        : palette.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
