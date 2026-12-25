import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// A heading with an icon that returns what is below it to the default.
class ProgramResetHeading extends StatelessWidget {
  const ProgramResetHeading({
    required this.title,
    required this.onReset,
    super.key,
  });

  final Widget title;

  /// Null while there is nothing to reset.
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        // Keeps a title of two lines off what is below it.
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: title,
          ),
        ),
        // Keeps its place, so nothing below jumps with the first change.
        Visibility(
          visible: onReset != null,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: IconButton(
            tooltip: context.l10n.programDaysReset,
            visualDensity: VisualDensity.compact,
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt),
          ),
        ),
      ],
    );
  }
}
