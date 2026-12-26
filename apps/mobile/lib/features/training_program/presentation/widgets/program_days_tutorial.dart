import 'package:fitness_challenge/app/widgets/gesture_tutorial.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_days_grid.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_days_wheel.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Space between the days and the wheel, also on the page.
const double programDaysWheelGap = 12;

/// Plays how the days are edited, one gesture after another. The days and the
/// wheel shown are copies laid over those at [link], so the plan stays as is.
Future<void> showProgramDaysTutorial(
  BuildContext context, {
  required LayerLink link,
  required ProgramCalendar calendar,
  required int week,
  required ProgramWeekLayout layout,
  required int today,
}) {
  final scenes = _DaysScenes(
    calendar: calendar,
    week: week,
    layout: layout,
    today: today,
  );
  final AppLocalizations l10n = context.l10n;
  return showGestureTutorial(
    context,
    link: link,
    lessons: <GestureLesson>[
      for (final _Lesson lesson in scenes.lessons)
        GestureLesson(
          caption: lesson.caption(l10n),
          duration: lesson.duration,
          build: (BuildContext context, double time, double width) =>
              scenes.build(context, lesson, time, width),
        ),
    ],
  );
}

enum _Lesson {
  turn(Duration(milliseconds: 5000)),
  swap(Duration(milliseconds: 5000)),
  rest(Duration(milliseconds: 3600));

  const _Lesson(this.duration);

  final Duration duration;

  String caption(AppLocalizations l10n) => switch (this) {
    turn => l10n.programTutorialTurn,
    swap => l10n.programTutorialSwap,
    rest => l10n.programTutorialRest,
  };
}

/// Draws the days, the wheel, and the finger during a lesson.
class _DaysScenes {
  _DaysScenes({
    required this.calendar,
    required this.week,
    required this.layout,
    required this.today,
  });

  final ProgramCalendar calendar;
  final int week;
  final ProgramWeekLayout layout;
  final int today;

  late final ProgramPhase _phase = calendar.phaseOf(week);

  /// Positions of the program week from Monday to Sunday.
  late final List<int> _positions = programWeekdayPositions(calendar);

  /// Weekdays the finger works with, 0 is Monday.
  late final int _from = _positions.indexWhere(_isDemanding);
  late final int _to = _positions.lastIndexWhere(
    (int position) => !_isDemanding(position),
  );
  late final int _light = _findLight();

  late final List<_Lesson> lessons = <_Lesson>[
    _Lesson.turn,
    if (_from >= 0 && _to >= 0) _Lesson.swap,
    if (_light >= 0) _Lesson.rest,
  ];

  bool _isDemanding(int position) => _phase.isDemanding(layout.order[position]);

  /// Light cardio, or a day already changed to a day off.
  int _findLight() {
    final int light = _positions.indexWhere(
      (int position) =>
          _phase.canRest(layout.order[position]) &&
          layout.partsAt(_phase, position).isNotEmpty,
    );
    return light >= 0
        ? light
        : _positions.indexWhere(
            (int position) => _phase.canRest(layout.order[position]),
          );
  }

  _Scene _sceneAt(
    BuildContext context,
    _Lesson lesson,
    double time,
    double width,
  ) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    Rect slot(int weekday) =>
        ProgramDaysGrid.slotOf(weekday, width, isRtl: isRtl);
    // In the corner of a day, so the hand does not cover its name.
    final Offset grip = slot(0).size.center(Offset.zero) * 0.6;
    double press(double from, double to) => tutorialPress(time, from, to);
    // There and back again, each with the finger down.
    final double way =
        tutorialProgress(time, 0.1, 0.42) - tutorialProgress(time, 0.58, 0.9);
    final double held = press(0.08, 0.44) + press(0.56, 0.92);

    switch (lesson) {
      case _Lesson.turn:
        const travel = 2;
        final double days = isRtl ? -way * travel : way * travel;
        final int whole = days.round();
        return _Scene(
          layout: layout.rotated(whole),
          turn: way * travel,
          shift: days - whole,
          finger: Offset(
            width / 2 + (way - 0.5) * travel * ProgramDaysWheel.dayExtent,
            slot(DateTime.daysPerWeek - 1).bottom +
                programDaysWheelGap +
                ProgramDaysWheel.height / 2,
          ),
          press: held,
        );
      case _Lesson.swap:
        final Offset center = Offset.lerp(
          slot(_from).center,
          slot(_to).center,
          way,
        )!;
        final Offset finger = center + grip;
        final bool isSwapped = time >= 0.44 && time < 0.92;
        final bool isHeld =
            (time >= 0.08 && time < 0.44) || (time >= 0.56 && time < 0.92);
        final int source = time < 0.5 ? _from : _to;
        final int target = _positions.indexWhere(
          (int position) => slot(_positions.indexOf(position)).contains(finger),
        );
        return _Scene(
          layout: isSwapped
              ? layout.swapped(_positions[_from], _positions[_to])
              : layout,
          finger: finger,
          press: held,
          lifted: isHeld ? _positions[source] : null,
          liftedAt: slot(source).topLeft + center - slot(source).center,
          targeted: isHeld && target >= 0 && target != source
              ? _positions[target]
              : null,
        );
      case _Lesson.rest:
        final double tap = press(0.2, 0.26) + press(0.68, 0.74);
        final bool isToggled = time >= 0.24 && time < 0.72;
        return _Scene(
          layout: isToggled
              ? layout.withRestToggled(_phase, _positions[_light])
              : layout,
          finger: slot(_light).center + grip + Offset(0, 14 * (1 - tap)),
          press: tap,
        );
    }
  }

  Widget build(
    BuildContext context,
    _Lesson lesson,
    double time,
    double width,
  ) {
    final _Scene scene = _sceneAt(context, lesson, time, width);
    final int? lifted = scene.lifted;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ProgramDaysGrid(
              calendar: calendar,
              week: week,
              layout: scene.layout,
              today: today,
              shift: AlwaysStoppedAnimation<double>(scene.shift),
              lifted: lifted,
              targeted: scene.targeted,
            ),
            const SizedBox(height: programDaysWheelGap),
            AnimatedOpacity(
              opacity: lesson == _Lesson.turn ? 1 : 0.25,
              duration: const Duration(milliseconds: 250),
              child: ProgramDaysWheelFace(
                turn: AlwaysStoppedAnimation<double>(scene.turn),
              ),
            ),
          ],
        ),
        if (lifted != null)
          Positioned(
            left: scene.liftedAt.dx,
            top: scene.liftedAt.dy,
            child: ProgramDaysGrid.liftedDay(
              context,
              calendar: calendar,
              week: week,
              layout: scene.layout,
              position: lifted,
              width: width,
            ),
          ),
        Positioned(
          left: scene.finger.dx - TutorialFinger.tip.dx,
          top: scene.finger.dy - TutorialFinger.tip.dy,
          child: TutorialFinger(press: scene.press),
        ),
      ],
    );
  }
}

/// What the days, the wheel, and the finger look like at one moment.
@immutable
class _Scene {
  const _Scene({
    required this.layout,
    required this.finger,
    required this.press,
    this.turn = 0,
    this.shift = 0,
    this.lifted,
    this.liftedAt = Offset.zero,
    this.targeted,
  });

  final ProgramWeekLayout layout;

  /// Tip of the finger.
  final Offset finger;

  /// From 0 above the screen to 1 on it.
  final double press;

  /// Days the wheel is turned to the right.
  final double turn;
  final double shift;

  /// Position of the day under the finger and where its corner is.
  final int? lifted;
  final Offset liftedAt;
  final int? targeted;
}
