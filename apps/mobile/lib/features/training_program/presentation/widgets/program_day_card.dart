import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_day_parts.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

List<ProgramPart> _partsOf(ProgramDayProgress day) => <ProgramPart>[
  for (final ProgramPartProgress part in day.parts) part.part,
];

List<ProgramPartDetail> _detailsOf(
  AppLocalizations l10n,
  ProgramDayProgress day,
  ProgramSchedule schedule,
  StandardLevel level,
) => <ProgramPartDetail>[
  for (final ProgramPart part in _partsOf(day))
    ProgramPartDetail.of(
      l10n,
      part: part,
      week: day.week,
      schedule: schedule,
      level: level,
    ),
];

/// Everything trained on one day. The same for today on Home and for the
/// detail of any other day.
class ProgramDayCard extends StatelessWidget {
  const ProgramDayCard({
    required this.day,
    required this.isToday,
    required this.schedule,
    required this.level,
    this.actions = const <Widget>[],
    super.key,
  });

  final ProgramDayProgress day;
  final bool isToday;
  final ProgramSchedule schedule;
  final StandardLevel level;

  /// Buttons below the trainings.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final List<ProgramPart> parts = _partsOf(day);
    final List<ProgramPartDetail> details = _detailsOf(
      l10n,
      day,
      schedule,
      level,
    );
    final int exercises = details.first.exercises.length;
    final String size = parts.length > 1
        ? l10n.homePlanParts(parts.length)
        : exercises > 0
        ? l10n.homePlanExercises(exercises)
        : '';
    final String length = l10n.cardioMinutes(programDayMinutes(details));
    final String date = programLongDate(context, day.date);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.gold),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              (isToday ? l10n.homePlanToday(date) : date).toUpperCase(),
              style: text.labelMedium?.copyWith(color: palette.gold),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 9, end: 8),
                  child: Icon(
                    Icons.circle,
                    size: 11,
                    color: programDayColor(parts, level, palette),
                  ),
                ),
                Expanded(
                  child: Text(
                    programDayTitle(l10n, parts).toUpperCase(),
                    style: text.headlineMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              spacing: 6,
              children: <Widget>[
                Icon(Icons.schedule, size: 16, color: palette.onSurfaceVariant),
                Expanded(
                  child: Text(
                    size.isEmpty ? length : '$length · $size',
                    style: text.labelMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ProgramDayParts(day: day, details: details),
            ...switch (day.status) {
              ProgramDayStatus.done ||
              ProgramDayStatus.partial ||
              ProgramDayStatus.missed => <Widget>[
                const SizedBox(height: 14),
                _Outcome(day: day),
              ],
              ProgramDayStatus.planned ||
              ProgramDayStatus.rest => const <Widget>[],
            },
            if (actions.isNotEmpty) const SizedBox(height: 16),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// How many parts were trained is added unless it was all of them.
String _trainedLabel(AppLocalizations l10n, ProgramDayProgress day) {
  if (day.isComplete) {
    return l10n.homePlanDone;
  }
  final String label = day.status == ProgramDayStatus.done
      ? l10n.homePlanDone
      : l10n.homePlanPartly;
  return '$label · '
      '${l10n.homePlanPartsDone(day.doneParts, day.parts.length)}';
}

class _Outcome extends StatelessWidget {
  const _Outcome({required this.day});

  final ProgramDayProgress day;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final (IconData icon, String label) = switch (day.status) {
      ProgramDayStatus.done => (
        Icons.check_circle_outline,
        _trainedLabel(l10n, day),
      ),
      ProgramDayStatus.partial => (
        Icons.incomplete_circle,
        _trainedLabel(l10n, day),
      ),
      _ => (Icons.close, l10n.homePlanMissed),
    };
    final Color color = day.isStarted ? palette.live : palette.onSurfaceVariant;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: <Widget>[
        Icon(icon, color: color),
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
        ),
      ],
    );
  }
}

/// One day on one row, on Home and among the days to change places with.
class ProgramDayRow extends StatelessWidget {
  const ProgramDayRow({
    required this.day,
    required this.schedule,
    required this.level,
    required this.onTap,
    this.isToday = false,
    this.trailing,
    super.key,
  });

  final ProgramDayProgress day;
  final ProgramSchedule schedule;
  final StandardLevel level;
  final VoidCallback? onTap;
  final bool isToday;

  /// Replaces the arrow of a day that opens.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final List<ProgramPart> parts = _partsOf(day);
    final Color? dot = programDayColor(parts, level, palette);
    final bool isQuiet = dot == null && !day.isCompetition;
    final String? status = switch (day.status) {
      ProgramDayStatus.done ||
      ProgramDayStatus.partial => _trainedLabel(l10n, day),
      ProgramDayStatus.missed => l10n.homePlanMissed,
      ProgramDayStatus.planned => l10n.cardioMinutes(
        programDayMinutes(_detailsOf(l10n, day, schedule, level)),
      ),
      ProgramDayStatus.rest => null,
    };
    final Widget? end =
        trailing ??
        switch (day.status) {
          _ when day.isCompetition => Icon(
            Icons.emoji_events_outlined,
            size: 20,
            color: palette.gold,
          ),
          _ when onTap != null => Icon(
            Icons.chevron_right,
            size: 20,
            color: palette.onSurfaceVariant,
          ),
          _ => null,
        };
    return Material(
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isToday ? palette.gold : palette.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              spacing: 12,
              children: <Widget>[
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(26),
                  child: Column(
                    children: <Widget>[
                      Text(
                        programWeekday(context, day.date).toUpperCase(),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        style: text.labelSmall,
                      ),
                      Text(
                        '${day.date.day}',
                        maxLines: 1,
                        style: text.titleMedium?.copyWith(
                          color: isQuiet ? palette.onSurfaceVariant : null,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: <Widget>[
                      Text(
                        day.isCompetition
                            ? l10n.programCompetitionDay
                            : programDayTitle(l10n, parts),
                        style: text.bodyMedium?.copyWith(
                          color: isQuiet ? palette.onSurfaceVariant : null,
                          fontWeight: isQuiet ? null : FontWeight.w600,
                        ),
                      ),
                      if (status != null)
                        Row(
                          spacing: 6,
                          children: <Widget>[
                            if (dot != null)
                              Icon(Icons.circle, size: 8, color: dot),
                            Expanded(
                              child: Text(
                                status,
                                style: text.labelMedium?.copyWith(
                                  color: switch (day.status) {
                                    ProgramDayStatus.done ||
                                    ProgramDayStatus.partial => palette.live,
                                    _ => palette.onSurfaceVariant,
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                ?end,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
