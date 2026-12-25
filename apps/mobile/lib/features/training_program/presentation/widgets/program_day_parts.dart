import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Trainings of one day in the order they are done.
class ProgramDayParts extends StatelessWidget {
  const ProgramDayParts({
    required this.day,
    required this.schedule,
    required this.level,
    super.key,
  });

  final ProgramDayProgress day;
  final ProgramSchedule schedule;
  final StandardLevel level;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: <Widget>[
        for (final ProgramPartProgress progress in day.parts)
          _Part(
            progress: progress,
            detail: ProgramPartDetail.of(
              context.l10n,
              part: progress.part,
              week: day.week,
              schedule: schedule,
              level: level,
            ),
            // The only training is already named in the title of the day.
            showTitle: day.parts.length > 1,
          ),
      ],
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.progress,
    required this.detail,
    required this.showTitle,
  });

  final ProgramPartProgress progress;
  final ProgramPartDetail detail;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final ProgramPart part = progress.part;
    final String? hint = detail.hint;
    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: <Widget>[
        if (showTitle)
          Text(programPartTitle(l10n, part), style: text.titleSmall),
        Text(detail.summary, style: text.bodySmall),
        if (detail.exercises.isNotEmpty) _Exercises(names: detail.exercises),
        if (hint != null) Text(hint, style: text.bodySmall),
      ],
    );
    if (!showTitle && part.attempts == 1) {
      return body;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: <Widget>[
        Icon(
          progress.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 20,
          color: progress.isDone ? palette.live : palette.outline,
        ),
        Expanded(child: body),
        if (part.attempts > 1)
          Text(
            l10n.homePlanPartsDone(progress.done, part.attempts),
            style: text.labelMedium?.copyWith(color: palette.onSurfaceVariant),
          ),
      ],
    );
  }
}

/// Exercise names in two columns, or in one when two would break words.
class _Exercises extends StatelessWidget {
  const _Exercises({required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final double twoColumns = MediaQuery.textScalerOf(context).scale(240);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth < twoColumns ? 1 : 2;
        return Wrap(
          runSpacing: 4,
          children: <Widget>[
            for (final String name in names)
              SizedBox(
                width: constraints.maxWidth / columns,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, right: 8),
                      child: Icon(Icons.circle, size: 5, color: palette.gold),
                    ),
                    Expanded(child: Text(name)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
