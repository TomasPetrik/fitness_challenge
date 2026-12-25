import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Trainings of one day in the order they are done.
class ProgramDayParts extends StatelessWidget {
  const ProgramDayParts({required this.day, required this.details, super.key});

  final ProgramDayProgress day;

  /// One for each part of [day], in the same order.
  final List<ProgramPartDetail> details;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: <Widget>[
        for (final (int index, ProgramPartProgress progress)
            in day.parts.indexed)
          _Part(
            progress: progress,
            detail: details[index],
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
        if (detail.exercises.isNotEmpty)
          _Exercises(exercises: detail.exercises),
        if (hint != null) Text(hint, style: text.bodySmall),
      ],
    );
    if (!showTitle) {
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
      ],
    );
  }
}

/// Exercises under each other with the weight or repetitions at the end.
class _Exercises extends StatelessWidget {
  const _Exercises({required this.exercises});

  final List<ProgramExerciseDetail> exercises;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      spacing: 4,
      children: <Widget>[
        for (final ProgramExerciseDetail exercise in exercises)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Icon(Icons.circle, size: 5, color: palette.gold),
              ),
              Expanded(child: Text(exercise.name)),
              if (exercise.value case final String value)
                Text(
                  value,
                  style: text.bodyMedium?.copyWith(
                    color: palette.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
