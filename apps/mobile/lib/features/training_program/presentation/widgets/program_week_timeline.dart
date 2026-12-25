import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/primary_cta.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_day_parts.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Seven days under each other. Today is open, the others take one row.
class ProgramWeekTimeline extends StatelessWidget {
  const ProgramWeekTimeline({
    required this.days,
    required this.today,
    required this.schedule,
    required this.level,
    required this.onStart,
    required this.onOpenDay,
    super.key,
  });

  final List<ProgramDayProgress> days;
  final DateTime today;
  final ProgramSchedule schedule;
  final StandardLevel level;
  final ValueChanged<ProgramPart> onStart;

  /// Detail of a day with the option to move it.
  final ValueChanged<ProgramDayProgress> onOpenDay;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final (int index, ProgramDayProgress day) in days.indexed)
          _TimelineEntry(
            status: day.status,
            isCompetition: day.isCompetition,
            isToday: day.date == today,
            isFirst: index == 0,
            isLast: index == days.length - 1,
            child: day.date == today && day.parts.isNotEmpty
                ? _TodayCard(
                    day: day,
                    schedule: schedule,
                    level: level,
                    onStart: onStart,
                    onMove: day.canMove ? () => onOpenDay(day) : null,
                  )
                : _DayRow(
                    day: day,
                    isToday: day.date == today,
                    level: level,
                    onTap:
                        day.status == ProgramDayStatus.rest ||
                            day.status == ProgramDayStatus.done
                        ? null
                        : () => onOpenDay(day),
                  ),
          ),
      ],
    );
  }
}

List<ProgramPart> _partsOf(ProgramDayProgress day) => <ProgramPart>[
  for (final ProgramPartProgress part in day.parts) part.part,
];

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.status,
    required this.isCompetition,
    required this.isToday,
    required this.isFirst,
    required this.isLast,
    required this.child,
  });

  final ProgramDayStatus status;
  final bool isCompetition;
  final bool isToday;
  final bool isFirst;
  final bool isLast;
  final Widget child;

  static const double _markTop = 10;
  static const double _markSize = 28;
  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Stack(
      children: <Widget>[
        PositionedDirectional(
          start: _markSize / 2,
          top: isFirst ? _markTop : 0,
          bottom: isLast ? null : 0,
          height: isLast ? _markTop : null,
          child: ColoredBox(
            color: palette.outlineVariant,
            child: const SizedBox(width: 1),
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: _markTop,
          child: _Mark(
            status: status,
            isCompetition: isCompetition,
            isToday: isToday,
            size: _markSize,
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: _markSize + 12,
            bottom: isLast ? 0 : _gap,
          ),
          child: child,
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({
    required this.status,
    required this.isCompetition,
    required this.isToday,
    required this.size,
  });

  final ProgramDayStatus status;
  final bool isCompetition;
  final bool isToday;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final bool isActive = isToday && status == ProgramDayStatus.planned;
    final (IconData icon, Color color) = switch (status) {
      _ when isCompetition => (Icons.flag_outlined, palette.gold),
      ProgramDayStatus.done => (Icons.check, palette.live),
      ProgramDayStatus.missed => (Icons.close, palette.onSurfaceVariant),
      ProgramDayStatus.rest => (
        Icons.nightlight_outlined,
        palette.onSurfaceVariant,
      ),
      ProgramDayStatus.planned => (
        isToday ? Icons.bolt : Icons.schedule,
        isToday ? primaryCtaForegroundColor(palette) : palette.onSurfaceVariant,
      ),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? palette.amber : palette.surfaceLow,
        border: Border.all(
          color: isActive
              ? palette.gold
              : status == ProgramDayStatus.done
              ? palette.live
              : palette.outlineVariant,
        ),
      ),
      child: Icon(icon, size: 16, color: color),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.isToday,
    required this.level,
    required this.onTap,
  });

  final ProgramDayProgress day;
  final bool isToday;
  final StandardLevel level;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final Color? dot = programDayColor(_partsOf(day), level, palette);
    final String? status = switch (day.status) {
      ProgramDayStatus.done => l10n.homePlanDone,
      ProgramDayStatus.missed when day.isStarted => l10n.homePlanPartsDone(
        day.doneParts,
        day.parts.length,
      ),
      ProgramDayStatus.missed => l10n.homePlanMissed,
      ProgramDayStatus.planned => l10n.homePlanPlanned,
      ProgramDayStatus.rest => null,
    };
    // Large text on a small phone leaves no room for both on one line.
    final bool isNarrow =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(320);
    final Widget title = Text(
      '${programWeekday(context, day.date)} ${day.date.day} – '
      '${day.isCompetition ? l10n.programCompetitionDay : programDayTitle(l10n, _partsOf(day))}',
      style: dot == null && !day.isCompetition
          ? text.bodyMedium?.copyWith(color: palette.onSurfaceVariant)
          : text.bodyMedium,
    );
    final Widget mark = status == null
        ? Icon(
            day.isCompetition
                ? Icons.emoji_events_outlined
                : Icons.self_improvement,
            size: 18,
            color: day.isCompetition ? palette.gold : palette.onSurfaceVariant,
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: <Widget>[
              if (day.status == ProgramDayStatus.done)
                Icon(Icons.check_circle_outline, size: 16, color: palette.live),
              Text(
                status.toUpperCase(),
                style: text.labelSmall?.copyWith(
                  color: day.status == ProgramDayStatus.done
                      ? palette.live
                      : null,
                ),
              ),
            ],
          );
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
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              spacing: 8,
              children: <Widget>[
                if (dot != null) Icon(Icons.circle, size: 9, color: dot),
                Expanded(
                  child: isNarrow
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: <Widget>[title, mark],
                        )
                      : title,
                ),
                if (!isNarrow) mark,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.day,
    required this.schedule,
    required this.level,
    required this.onStart,
    required this.onMove,
  });

  final ProgramDayProgress day;
  final ProgramSchedule schedule;
  final StandardLevel level;
  final ValueChanged<ProgramPart> onStart;

  /// Null for a day that stays in place.
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final List<ProgramPart> parts = _partsOf(day);
    final List<ProgramPartDetail> details = <ProgramPartDetail>[
      for (final ProgramPart part in parts)
        ProgramPartDetail.of(
          l10n,
          part: part,
          week: day.week,
          schedule: schedule,
          level: level,
        ),
    ];
    final int exercises = details.first.exercises.length;
    final String size = parts.length > 1
        ? l10n.homePlanParts(parts.length)
        : exercises > 0
        ? l10n.homePlanExercises(exercises)
        : '';
    final String length = l10n.cardioMinutes(programDayMinutes(details));
    final ProgramPart? next = day.nextPart;
    final VoidCallback? onMove = this.onMove;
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
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: <Widget>[
                Text(
                  l10n
                      .homePlanToday(programLongDate(context, day.date))
                      .toUpperCase(),
                  style: text.labelMedium?.copyWith(color: palette.gold),
                ),
                Text(
                  size.isEmpty ? length : '$size · $length',
                  style: text.labelMedium?.copyWith(
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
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
            const Divider(height: 20),
            ProgramDayParts(day: day, schedule: schedule, level: level),
            const SizedBox(height: 14),
            if (next == null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: <Widget>[
                  Icon(Icons.check_circle_outline, color: palette.live),
                  Text(
                    l10n.homePlanDone.toUpperCase(),
                    style: text.labelLarge?.copyWith(color: palette.live),
                  ),
                ],
              )
            else
              PrimaryCtaButton.icon(
                icon: Icons.play_arrow_outlined,
                label: parts.length > 1
                    ? '${l10n.start}: ${programPartTitle(l10n, next)}'
                    : l10n.homePlanStartTraining,
                onPressed: () => onStart(next),
              ),
            if (onMove != null) ...<Widget>[
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: onMove,
                style: TextButton.styleFrom(
                  foregroundColor: palette.onSurfaceVariant,
                ),
                icon: const Icon(Icons.event_outlined),
                label: Text(l10n.homePlanMove),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
