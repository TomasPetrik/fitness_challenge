import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/primary_cta.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Monday to Sunday with the training of each day. A day dragged onto another
/// one changes places with it.
class ProgramDaysGrid extends StatelessWidget {
  const ProgramDaysGrid({
    required this.calendar,
    required this.week,
    required this.layout,
    required this.today,
    required this.shift,
    this.onSwap,
    this.onToggleRest,
    this.lifted,
    this.targeted,
    super.key,
  });

  final ProgramCalendar calendar;
  final int week;
  final ProgramWeekLayout layout;

  /// Weekday of today. The days repeat every week, so it has a frame in any
  /// of them.
  final int today;

  /// Part of a day the trainings are moved by, later when positive.
  final ValueListenable<double> shift;
  final void Function(int from, int to)? onSwap;
  final ValueChanged<int>? onToggleRest;

  /// Days drawn as if one was dragged over the other, for the tutorial.
  final int? lifted;
  final int? targeted;

  static const int _columns = 4;
  static const double _gap = 12;

  /// Where the day is in a grid of [width]. Monday is 0, and Sunday fills the
  /// rest of the second row.
  static Rect slotOf(int weekday, double width, {bool isRtl = false}) {
    final double side = (width - _gap * (_columns - 1)) / _columns;
    final double start = (weekday % _columns) * (side + _gap);
    final double extent = weekday == ProgramWeekLayout.length - 1
        ? side * 2 + _gap
        : side;
    return Rect.fromLTWH(
      isRtl ? width - start - extent : start,
      (weekday ~/ _columns) * (side + _gap),
      extent,
      side,
    );
  }

  /// The day as it looks under a finger that drags it.
  static Widget liftedDay(
    BuildContext context, {
    required ProgramCalendar calendar,
    required int week,
    required ProgramWeekLayout layout,
    required int position,
    required double width,
  }) {
    final DateTime date = calendar.dateOf(week, position);
    final ProgramPhase phase = calendar.phaseOf(week);
    return _LiftedDay(
      child: _DayFace(
        size: slotOf(date.weekday - 1, width).size,
        weekday: programWeekday(context, date),
        label: programDayShortTitle(
          context.l10n,
          layout.partsAt(phase, position),
        ),
        isDemanding: phase.isDemanding(layout.order[position]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: <Widget>[
            for (final int position in programWeekdayPositions(calendar))
              _DayTile(
                key: ValueKey<String>('program-day-$position'),
                position: position,
                date: calendar.dateOf(week, position),
                isToday: calendar.dateOf(week, position).weekday == today,
                phase: calendar.phaseOf(week),
                layout: layout,
                shift: shift,
                size: slotOf(
                  calendar.dateOf(week, position).weekday - 1,
                  constraints.maxWidth,
                ).size,
                onSwap: onSwap,
                onToggleRest: onToggleRest,
                isLifted: position == lifted,
                isTargeted: position == targeted,
              ),
          ],
        );
      },
    );
  }
}

/// Positions of a program week ordered from Monday to Sunday.
List<int> programWeekdayPositions(ProgramCalendar calendar) {
  final int monday = (DateTime.monday - calendar.startDate.weekday) % 7;
  return <int>[
    for (var day = 0; day < ProgramWeekLayout.length; day++)
      (monday + day) % ProgramWeekLayout.length,
  ];
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.position,
    required this.date,
    required this.isToday,
    required this.phase,
    required this.layout,
    required this.shift,
    required this.size,
    required this.onSwap,
    required this.onToggleRest,
    required this.isLifted,
    required this.isTargeted,
    super.key,
  });

  final int position;
  final DateTime date;
  final bool isToday;
  final ProgramPhase phase;
  final ProgramWeekLayout layout;
  final ValueListenable<double> shift;
  final Size size;
  final void Function(int from, int to)? onSwap;
  final ValueChanged<int>? onToggleRest;
  final bool isLifted;
  final bool isTargeted;

  /// This day with the training that is at [source].
  _DayFace _face(BuildContext context, int source, {double labelOffset = 0}) {
    return _DayFace(
      size: size,
      weekday: programWeekday(context, date),
      label: programDayShortTitle(context.l10n, layout.partsAt(phase, source)),
      isDemanding: phase.isDemanding(layout.order[source]),
      labelOffset: labelOffset,
    );
  }

  /// The training on its way out and the one that follows it in.
  Widget _turningFace(BuildContext context, double shift) {
    final int previous =
        (position - shift.sign.toInt()) % ProgramWeekLayout.length;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final double moved = (isRtl ? -shift : shift) * size.width;
    final double entering = moved - moved.sign * size.width;
    return Stack(
      children: <Widget>[
        ClipRect(
          clipper: _SlotClipper(moved),
          child: _face(context, position, labelOffset: moved),
        ),
        ExcludeSemantics(
          child: ClipRect(
            clipper: _SlotClipper(entering),
            child: _face(context, previous, labelOffset: entering),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final int day = layout.order[position];
    final _DayFace face = _face(context, position);
    final Widget tile = DragTarget<int>(
      onWillAcceptWithDetails: (DragTargetDetails<int> details) =>
          details.data != position,
      onAcceptWithDetails: (DragTargetDetails<int> details) =>
          onSwap?.call(details.data, position),
      builder: (BuildContext context, List<int?> incoming, _) {
        // Wins over the scroll of the page, the page scrolls outside the days.
        return Draggable<int>(
          data: position,
          maxSimultaneousDrags: 1,
          onDragStarted: () => unawaited(HapticFeedback.selectionClick()),
          feedback: _LiftedDay(child: face),
          childWhenDragging: Opacity(opacity: _leftBehind, child: face),
          child: GestureDetector(
            onTap: phase.canRest(day)
                ? () => onToggleRest?.call(position)
                : null,
            child: isLifted
                ? Opacity(opacity: _leftBehind, child: face)
                : incoming.isEmpty && !isTargeted
                ? ValueListenableBuilder<double>(
                    valueListenable: shift,
                    builder: (BuildContext context, double shift, _) =>
                        shift == 0 ? face : _turningFace(context, shift),
                  )
                : face.targeted(),
          ),
        );
      },
    );
    return isToday ? ProgramTodayFrame(child: tile) : tile;
  }
}

/// Opacity of the place a dragged day comes from.
const double _leftBehind = 0.3;

class _LiftedDay extends StatelessWidget {
  const _LiftedDay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Opacity(opacity: 0.9, child: child),
    );
  }
}

/// Drawn around the day, so it stays in place while the trainings move.
class ProgramTodayFrame extends StatelessWidget {
  const ProgramTodayFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.programDaysToday,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppPalette.of(context).live,
            width: 3,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// The part of a day covered by a training moved sideways by [offset].
class _SlotClipper extends CustomClipper<Rect> {
  const _SlotClipper(this.offset);

  final double offset;

  @override
  Rect getClip(Size size) {
    final Rect slot = Offset.zero & size;
    return slot.intersect(slot.translate(offset, 0));
  }

  @override
  bool shouldReclip(_SlotClipper oldClipper) => oldClipper.offset != offset;
}

class _DayFace extends StatelessWidget {
  const _DayFace({
    required this.size,
    required this.weekday,
    required this.label,
    required this.isDemanding,
    this.labelOffset = 0,
    this.isTargeted = false,
  });

  final Size size;
  final String weekday;
  final String label;
  final bool isDemanding;

  /// The weekday stays in place, only the training moves.
  final double labelOffset;
  final bool isTargeted;

  _DayFace targeted() => _DayFace(
    size: size,
    weekday: weekday,
    label: label,
    isDemanding: isDemanding,
    isTargeted: true,
  );

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final Color foreground = isDemanding
        ? primaryCtaForegroundColor(palette)
        : palette.onSurfaceVariant;
    return Semantics(
      container: true,
      child: Container(
        width: size.width,
        height: size.height,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: isDemanding ? palette.amber : palette.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isTargeted
                ? palette.onSurface
                : isDemanding
                ? palette.gold
                : palette.outlineVariant,
            width: isTargeted ? 2 : 1,
          ),
        ),
        // Halves of the same height keep the weekday still when a training
        // with a longer name passes.
        child: Column(
          spacing: 4,
          children: <Widget>[
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: Text(
                  weekday,
                  style: text.headlineSmall?.copyWith(color: foreground),
                ),
              ),
            ),
            Expanded(
              child: Transform.translate(
                offset: Offset(labelOffset, 0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: Text(
                    label.toUpperCase().replaceFirst(' ', '\n'),
                    textAlign: TextAlign.center,
                    style: text.labelSmall?.copyWith(color: foreground),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
