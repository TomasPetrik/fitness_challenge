import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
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
  return showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.78),
    transitionDuration: const Duration(milliseconds: 250),
    transitionBuilder: (_, Animation<double> animation, _, Widget child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (_, _, _) => _Tutorial(
      link: link,
      calendar: calendar,
      week: week,
      layout: layout,
      today: today,
    ),
  );
}

enum _Lesson {
  turn(Duration(milliseconds: 5000)),
  swap(Duration(milliseconds: 5000)),
  rest(Duration(milliseconds: 3600));

  const _Lesson(this.duration);

  /// Of one round. It ends as it began, so it can repeat without a jump.
  final Duration duration;

  String caption(AppLocalizations l10n) => switch (this) {
    turn => l10n.programTutorialTurn,
    swap => l10n.programTutorialSwap,
    rest => l10n.programTutorialRest,
  };
}

class _Tutorial extends StatefulWidget {
  const _Tutorial({
    required this.link,
    required this.calendar,
    required this.week,
    required this.layout,
    required this.today,
  });

  final LayerLink link;
  final ProgramCalendar calendar;
  final int week;
  final ProgramWeekLayout layout;
  final int today;

  @override
  State<_Tutorial> createState() => _TutorialState();
}

class _TutorialState extends State<_Tutorial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _round = AnimationController(vsync: this);
  late final ProgramPhase _phase = widget.calendar.phaseOf(widget.week);

  /// Positions of the program week from Monday to Sunday.
  late final List<int> _positions = programWeekdayPositions(widget.calendar);

  /// Weekdays the finger works with, 0 is Monday.
  late final int _from = _positions.indexWhere(_isDemanding);
  late final int _to = _positions.lastIndexWhere(
    (int position) => !_isDemanding(position),
  );
  late final int _light = _findLight();

  late final List<_Lesson> _lessons = <_Lesson>[
    _Lesson.turn,
    if (_from >= 0 && _to >= 0) _Lesson.swap,
    if (_light >= 0) _Lesson.rest,
  ];
  var _index = 0;

  _Lesson get _lesson => _lessons[_index];
  bool get _isLast => _index == _lessons.length - 1;

  bool _isDemanding(int position) =>
      _phase.isDemanding(widget.layout.order[position]);

  /// Light cardio, or a day already changed to a day off.
  int _findLight() {
    final int light = _positions.indexWhere(
      (int position) =>
          _phase.canRest(widget.layout.order[position]) &&
          widget.layout.partsAt(_phase, position).isNotEmpty,
    );
    return light >= 0
        ? light
        : _positions.indexWhere(
            (int position) => _phase.canRest(widget.layout.order[position]),
          );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _play();
  }

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  void _play() {
    if (MediaQuery.disableAnimationsOf(context)) {
      // A still picture in the middle of the gesture.
      _round.value = 0.3;
      return;
    }
    _round
      ..duration = _lesson.duration
      ..value = 0;
    unawaited(_round.repeat());
  }

  void _next() {
    if (_isLast) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _index++);
    _play();
  }

  _Scene _sceneAt(double time, double width) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final ProgramWeekLayout layout = widget.layout;
    Rect slot(int weekday) =>
        ProgramDaysGrid.slotOf(weekday, width, isRtl: isRtl);
    // In the corner of a day, so the hand does not cover its name.
    final Offset grip = slot(0).size.center(Offset.zero) * 0.6;
    // There and back again, each with the finger down.
    double progress(double from, double to) => Curves.easeInOut.transform(
      ((time - from) / (to - from)).clamp(0.0, 1.0),
    );
    double press(double from, double to) =>
        progress(from - 0.04, from) - progress(to, to + 0.04);
    final double way = progress(0.1, 0.42) - progress(0.58, 0.9);
    final double held = press(0.08, 0.44) + press(0.56, 0.92);

    switch (_lesson) {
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

  Widget _buildScene(BuildContext context, double width) {
    final _Scene scene = _sceneAt(_round.value, width);
    final int? lifted = scene.lifted;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ProgramDaysGrid(
              calendar: widget.calendar,
              week: widget.week,
              layout: scene.layout,
              today: widget.today,
              shift: AlwaysStoppedAnimation<double>(scene.shift),
              lifted: lifted,
              targeted: scene.targeted,
            ),
            const SizedBox(height: programDaysWheelGap),
            AnimatedOpacity(
              opacity: _lesson == _Lesson.turn ? 1 : 0.25,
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
              calendar: widget.calendar,
              week: widget.week,
              layout: scene.layout,
              position: lifted,
              width: width,
            ),
          ),
        Positioned(
          left: scene.finger.dx - _Finger.tip.dx,
          top: scene.finger.dy - _Finger.tip.dy,
          child: _Finger(press: scene.press),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    const inset = 8.0;
    final double width = widget.link.leaderSize?.width ?? 0;
    return Stack(
      children: <Widget>[
        Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: widget.link,
            showWhenUnlinked: false,
            offset: const Offset(-inset, -inset),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Material(
                  color: palette.canvas,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(inset),
                    child: SizedBox(
                      width: width,
                      child: AnimatedBuilder(
                        animation: _round,
                        builder: (BuildContext context, _) =>
                            _buildScene(context, width),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: _LessonCard(
              caption: _lesson.caption(context.l10n),
              index: _index,
              count: _lessons.length,
              onNext: _next,
              onSkip: _isLast ? null : () => Navigator.of(context).pop(),
            ),
          ),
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

class _Finger extends StatelessWidget {
  const _Finger({required this.press});

  final double press;

  static const double _size = 52;

  /// Where the icon points.
  static const Offset tip = Offset(_size * 10 / 24, _size * 3 / 24);

  @override
  Widget build(BuildContext context) {
    const touch = 40.0;
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: tip.dx - touch / 2,
            top: tip.dy - touch / 2,
            child: Transform.scale(
              scale: 0.4 + 0.6 * press,
              child: Container(
                width: touch,
                height: touch,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.45 * press),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.35 * press),
                  ),
                ),
              ),
            ),
          ),
          Transform.scale(
            scale: 1.12 - 0.12 * press,
            origin: tip - const Offset(_size / 2, _size / 2),
            child: const Icon(
              Icons.pan_tool_alt,
              size: _size,
              color: Colors.white,
              shadows: <Shadow>[
                Shadow(blurRadius: 3),
                Shadow(blurRadius: 10, color: Colors.black54),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.caption,
    required this.index,
    required this.count,
    required this.onNext,
    required this.onSkip,
  });

  final String caption;
  final int index;
  final int count;
  final VoidCallback onNext;

  /// Null on the last lesson, where nothing is left to skip.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: onSkip == null
                        ? null
                        : TextButton(
                            onPressed: onSkip,
                            child: _ButtonLabel(l10n.programTutorialSkip),
                          ),
                  ),
                ),
                for (var dot = 0; dot < count; dot++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: dot == index
                          ? palette.gold
                          : palette.outlineVariant,
                    ),
                  ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: onNext,
                      child: _ButtonLabel(
                        onSkip == null
                            ? l10n.programTutorialDone
                            : l10n.programTutorialNext,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One line also with large text on a narrow phone.
class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1));
  }
}
