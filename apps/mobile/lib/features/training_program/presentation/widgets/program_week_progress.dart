import 'package:fch_design/fch_design.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:flutter/material.dart';

/// The training days of a week as pieces of one bar. Each piece is
/// filled by the trained parts of its day, also when the day counts as done
/// without all of them.
class ProgramWeekProgress extends StatelessWidget {
  const ProgramWeekProgress({
    required this.days,
    required this.today,
    super.key,
  });

  /// Training days in the order of the week, without the days off.
  final List<ProgramDayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 5,
      children: <Widget>[
        for (final ProgramDayProgress day in days)
          Expanded(
            child: _DayPiece(day: day, isToday: day.date == today),
          ),
      ],
    );
  }
}

class _DayPiece extends StatelessWidget {
  const _DayPiece({required this.day, required this.isToday});

  final ProgramDayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final bool isMissed = day.status == ProgramDayStatus.missed;
    final double filled = day.parts.isEmpty
        ? 0
        : day.doneParts / day.parts.length;
    return Container(
      height: 8,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isMissed
            ? null
            : isToday
            ? palette.amber
            : palette.surfaceHighest,
        borderRadius: BorderRadius.circular(4),
      ),
      foregroundDecoration: isMissed
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: palette.outline, width: 1.5),
            )
          : null,
      alignment: AlignmentDirectional.centerStart,
      child: filled == 0
          ? null
          : FractionallySizedBox(
              widthFactor: filled,
              heightFactor: 1,
              child: ColoredBox(color: palette.live),
            ),
    );
  }
}
