import 'dart:async';
import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Wheel turned sideways that moves every training of the week. It always
/// stops on a whole day.
class ProgramDaysWheel extends StatefulWidget {
  const ProgramDaysWheel({required this.onTurn, super.key});

  /// Days turned since the wheel was built, also between two days. It grows
  /// towards later days.
  final ValueChanged<double> onTurn;

  /// About one day in the grid, so the trainings keep up with the finger.
  static const double dayExtent = 88;
  static const double height = 52;

  @override
  State<ProgramDaysWheel> createState() => _ProgramDaysWheelState();
}

class _ProgramDaysWheelState extends State<ProgramDaysWheel>
    with SingleTickerProviderStateMixin {
  /// With [Curves.easeOutCubic] the wheel leaves the finger at its speed when
  /// the coast is a third of the duration.
  static const Duration _settleDuration = Duration(milliseconds: 450);
  static const double _coastSeconds = 0.15;

  /// Days turned to the right.
  late final AnimationController _turn = AnimationController.unbounded(
    vsync: this,
  )..addListener(_report);

  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _report() => widget.onTurn(_isRtl ? -_turn.value : _turn.value);

  void _drag(DragUpdateDetails details) {
    _turn.value += details.delta.dx / ProgramDaysWheel.dayExtent;
  }

  /// Stops on the day the wheel would coast to at [velocity] days a second.
  void _settle([double velocity = 0]) {
    _animateTo((_turn.value + velocity * _coastSeconds).roundToDouble());
  }

  void _step(int days) {
    _animateTo(_turn.value.roundToDouble() + (_isRtl ? -days : days));
  }

  void _animateTo(double target) {
    unawaited(
      _turn.animateTo(
        target,
        duration: _settleDuration,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.l10n.programDaysRotate,
      onIncrease: () => _step(1),
      onDecrease: () => _step(-1),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onHorizontalDragDown: (_) => _turn.stop(),
        onHorizontalDragUpdate: _drag,
        onHorizontalDragEnd: (DragEndDetails details) => _settle(
          details.velocity.pixelsPerSecond.dx / ProgramDaysWheel.dayExtent,
        ),
        onHorizontalDragCancel: _settle,
        child: ProgramDaysWheelFace(turn: _turn),
      ),
    );
  }
}

/// The wheel as it looks when turned by [turn] days to the right.
class ProgramDaysWheelFace extends StatelessWidget {
  const ProgramDaysWheelFace({required this.turn, super.key});

  final Animation<double> turn;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return SizedBox(
      height: ProgramDaysWheel.height,
      child: Row(
        // The arrows show directions on the screen, not of the text.
        textDirection: TextDirection.ltr,
        spacing: 4,
        children: <Widget>[
          Icon(Icons.keyboard_arrow_left, color: palette.gold),
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _WheelPainter(
                turn: turn,
                dayExtent: ProgramDaysWheel.dayExtent,
                palette: palette,
              ),
            ),
          ),
          Icon(Icons.keyboard_arrow_right, color: palette.gold),
        ],
      ),
    );
  }
}

/// Front of a cylinder with a longer notch for every day.
class _WheelPainter extends CustomPainter {
  _WheelPainter({
    required this.turn,
    required this.dayExtent,
    required this.palette,
  }) : super(repaint: turn);

  final Animation<double> turn;
  final double dayExtent;
  final AppPalette palette;

  static const int _notchesPerDay = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    final RRect body = RRect.fromRectAndRadius(
      bounds.deflate(0.5),
      const Radius.circular(12),
    );
    canvas
      ..drawRRect(
        body,
        Paint()
          ..shader = LinearGradient(
            colors: <Color>[
              palette.surfaceLow,
              palette.surfaceHigh,
              palette.surfaceLow,
            ],
          ).createShader(bounds),
      )
      ..drawRRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = palette.outlineVariant,
      );

    final double radius = size.width / 2;
    final double spacing = dayExtent / _notchesPerDay;
    final double shift = turn.value * dayExtent;
    final double reach = radius * math.pi / 2;
    final int first = ((-reach - shift) / spacing).ceil();
    final int last = ((reach - shift) / spacing).floor();
    for (var notch = first; notch <= last; notch++) {
      final double angle = (notch * spacing + shift) / radius;
      final double depth = math.cos(angle);
      final bool isDay = notch % _notchesPerDay == 0;
      _line(
        canvas,
        size,
        x: radius + (radius - 4) * math.sin(angle),
        height: size.height * (isDay ? 0.5 : 0.28),
        width: (isDay ? 2.5 : 1.5) * math.max(depth, 0.4),
        color: (isDay ? palette.onSurface : palette.onSurfaceVariant)
            .withValues(alpha: depth * (isDay ? 1 : 0.7)),
      );
    }
    _line(
      canvas,
      size,
      x: radius,
      height: size.height - 12,
      width: 3,
      color: palette.gold,
    );
  }

  void _line(
    Canvas canvas,
    Size size, {
    required double x,
    required double height,
    required double width,
    required Color color,
  }) {
    canvas.drawLine(
      Offset(x, (size.height - height) / 2),
      Offset(x, (size.height + height) / 2),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_WheelPainter oldDelegate) {
    return oldDelegate.palette != palette || oldDelegate.turn != turn;
  }
}
