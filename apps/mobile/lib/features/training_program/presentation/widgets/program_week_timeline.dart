import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/primary_cta.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_day_card.dart';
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
                : ProgramDayRow(
                    day: day,
                    isToday: day.date == today,
                    schedule: schedule,
                    level: level,
                    onTap: day.status == ProgramDayStatus.rest
                        ? null
                        : () => onOpenDay(day),
                  ),
          ),
      ],
    );
  }
}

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

  static const double _markTop = 16;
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
      ProgramDayStatus.partial => (Icons.incomplete_circle, palette.live),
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
    final ProgramPart? next = day.nextPart;
    final VoidCallback? onMove = this.onMove;
    return ProgramDayCard(
      day: day,
      isToday: true,
      schedule: schedule,
      level: level,
      actions: <Widget>[
        if (next != null)
          PrimaryCtaButton.icon(
            icon: Icons.play_arrow_outlined,
            label: day.parts.length > 1
                ? '${l10n.start}: ${programPartTitle(l10n, next)}'
                : l10n.homePlanStartTraining,
            onPressed: () => onStart(next),
          ),
        if (onMove != null) ...<Widget>[
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: onMove,
            style: TextButton.styleFrom(
              foregroundColor: AppPalette.of(context).onSurfaceVariant,
            ),
            icon: const Icon(Icons.event_outlined),
            label: Text(l10n.homePlanMove),
          ),
        ],
      ],
    );
  }
}
