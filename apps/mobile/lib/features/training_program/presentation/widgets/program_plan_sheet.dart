import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_days_grid.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat, toBeginningOfSentenceCase;

/// The whole plan by months, with the trainings of the chosen day below.
Future<void> showProgramPlanSheet(
  BuildContext context, {
  required ProgramCalendar calendar,
  required DateTime now,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: AppPalette.of(context).surfaceLow,
    // The same height for every day, so the month does not jump.
    builder: (BuildContext context) => FractionallySizedBox(
      heightFactor: 0.95,
      // The trainings end above the home indicator, not only when scrolled.
      child: SafeArea(
        top: false,
        child: _PlanSheet(calendar: calendar, today: addDays(now, 0)),
      ),
    ),
  );
}

class _PlanSheet extends StatefulWidget {
  const _PlanSheet({required this.calendar, required this.today});

  final ProgramCalendar calendar;
  final DateTime today;

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  ProgramCalendar get _calendar => widget.calendar;

  /// Today, or the closest day of the plan.
  late DateTime _selected = _inPlan(widget.today);

  DateTime _inPlan(DateTime date) {
    if (date.isBefore(_calendar.startDate)) {
      return _calendar.startDate;
    }
    return _calendar.isOver(date) ? _calendar.endDate : date;
  }

  /// First of the month [months] away. Null when the plan has no day there.
  DateTime? _month(int months) {
    final DateTime month = DateTime(_selected.year, _selected.month + months);
    final DateTime last = DateTime(month.year, month.month + 1, 0);
    return last.isBefore(_calendar.startDate) || _calendar.isOver(month)
        ? null
        : month;
  }

  VoidCallback? _open(DateTime? month) =>
      month == null ? null : () => setState(() => _selected = _inPlan(month));

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations material = MaterialLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final VoidCallback? previous = _open(_month(-1));
    final VoidCallback? next = _open(_month(1));
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                tooltip: material.previousMonthTooltip,
                onPressed: previous,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  toBeginningOfSentenceCase(
                    DateFormat(
                      'LLLL y',
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(_selected),
                  ),
                  textAlign: TextAlign.center,
                  style: text.titleLarge,
                ),
              ),
              IconButton(
                tooltip: material.nextMonthTooltip,
                onPressed: next,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onHorizontalDragEnd: (DragEndDetails details) {
              final double velocity = details.primaryVelocity ?? 0;
              if (velocity != 0) {
                ((velocity < 0) != isRtl ? next : previous)?.call();
              }
            },
            child: _MonthGrid(
              calendar: _calendar,
              selected: _selected,
              today: widget.today,
              onSelect: (DateTime date) => setState(() => _selected = date),
            ),
          ),
          const Divider(height: 24),
          _DayDetail(calendar: _calendar, date: _selected),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.calendar,
    required this.selected,
    required this.today,
    required this.onSelect,
  });

  final ProgramCalendar calendar;
  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;

  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime first = DateTime(selected.year, selected.month);
    final DateTime monday = addDays(first, DateTime.monday - first.weekday);
    final int days = DateTime(selected.year, selected.month + 1, 0).day;
    final int weeks = ((daysBetween(monday, first) + days) / 7).ceil();
    return Column(
      spacing: _gap,
      children: <Widget>[
        ExcludeSemantics(
          child: Row(
            spacing: _gap,
            children: <Widget>[
              for (var day = 0; day < DateTime.daysPerWeek; day++)
                Expanded(
                  child: Text(
                    programWeekday(context, addDays(monday, day)),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: text.labelSmall?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (var week = 0; week < weeks; week++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: <Widget>[
              for (var day = 0; day < DateTime.daysPerWeek; day++)
                Expanded(child: _cell(addDays(monday, week * 7 + day))),
            ],
          ),
      ],
    );
  }

  Widget _cell(DateTime date) {
    if (date.month != selected.month) {
      return const SizedBox.shrink();
    }
    final bool isPlanned =
        !date.isBefore(calendar.startDate) && !calendar.isOver(date);
    final Widget cell = _DayCell(
      key: ValueKey<String>('plan-day-${dateToText(date)}'),
      date: date,
      parts: isPlanned
          ? calendar.partsOf(calendar.weekAt(date), calendar.positionAt(date))
          : null,
      level: calendar.inputs.level,
      isCompetition: _isCompetition(calendar, date),
      isSelected: date == selected,
      onTap: () => onSelect(date),
    );
    return date == today ? ProgramTodayFrame(child: cell) : cell;
  }
}

bool _isCompetition(ProgramCalendar calendar, DateTime date) =>
    calendar.inputs.endsWithCompetition && date == calendar.endDate;

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.parts,
    required this.level,
    required this.isCompetition,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final DateTime date;

  /// Null outside of the plan.
  final List<ProgramPart>? parts;
  final StandardLevel level;
  final bool isCompetition;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _height = 56;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final List<ProgramPart>? parts = this.parts;
    if (parts == null) {
      // Only as high as the date, so a week outside of the plan takes less.
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          '${date.day}',
          textAlign: TextAlign.center,
          textScaler: TextScaler.noScaling,
          style: text.titleSmall?.copyWith(color: palette.outline),
        ),
      );
    }
    final bool isRest = parts.isEmpty && !isCompetition;
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${programLongDate(context, date)}, '
          '${isCompetition ? l10n.programCompetitionDay : programDayTitle(l10n, parts)}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          decoration: BoxDecoration(
            color: isRest ? null : palette.surfaceHigh,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? palette.onSurface : palette.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          // Seven days fit next to each other only with small letters. The
          // day below the month has them in full size.
          child: MediaQuery.withNoTextScaling(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 2,
              children: <Widget>[
                Text('${date.day}', style: text.titleSmall),
                if (isCompetition)
                  Icon(
                    Icons.emoji_events_outlined,
                    size: 20,
                    color: palette.gold,
                  )
                else ...<Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      programDayMark(l10n, parts),
                      style: text.labelSmall?.copyWith(
                        fontSize: 10,
                        letterSpacing: 0,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 3,
                    children: <Widget>[
                      for (final ProgramPart part in parts)
                        _Dot(part: part, level: level, size: 6),
                      if (parts.isEmpty) const SizedBox(height: 6),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.part, required this.level, required this.size});

  final ProgramPart part;
  final StandardLevel level;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.circle,
      size: size,
      color: protocolMarkColor(part.kindFor(level), AppPalette.of(context)),
    );
  }
}

/// Trainings of one day with their numbers.
class _DayDetail extends StatelessWidget {
  const _DayDetail({required this.calendar, required this.date});

  final ProgramCalendar calendar;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final int week = calendar.weekAt(date);
    final StandardLevel level = calendar.inputs.level;
    final List<ProgramPart> parts = calendar.partsOf(
      week,
      calendar.positionAt(date),
    );
    final ProgramSchedule schedule = calendar.scheduleOf(week);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          programLongDate(context, date).toUpperCase(),
          style: text.labelMedium?.copyWith(color: palette.gold),
        ),
        const SizedBox(height: 4),
        Text(
          _isCompetition(calendar, date)
              ? l10n.programCompetitionDay
              : programDayTitle(l10n, parts),
          style: text.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          '${l10n.homePlanWeek(week, calendar.weekCount)} · '
          '${programPhaseTitle(l10n, calendar.phaseOf(week))}',
          style: text.bodySmall,
        ),
        for (final ProgramPart part in parts)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _Dot(part: part, level: level, size: 10),
                ),
                Expanded(
                  child: _PartDetail(
                    title: programPartTitle(l10n, part),
                    detail: ProgramPartDetail.of(
                      l10n,
                      part: part,
                      week: week,
                      schedule: schedule,
                      level: level,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PartDetail extends StatelessWidget {
  const _PartDetail({required this.title, required this.detail});

  final String title;
  final ProgramPartDetail detail;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String? hint = detail.hint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: <Widget>[
        Text(title, style: text.titleSmall),
        Text(detail.summary, style: text.bodySmall),
        if (detail.exercises.isNotEmpty)
          Text(
            detail.exercises
                .map(
                  (ProgramExerciseDetail exercise) =>
                      <String>[exercise.name, ?exercise.value].join(' '),
                )
                .join(' · '),
            style: text.bodySmall,
          ),
        if (hint != null) Text(hint, style: text.bodySmall),
      ],
    );
  }
}
