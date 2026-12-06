import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// One lap as a horizontal capsule. Easy runs along the top into the red
/// sprint at the right, then the bottom arrow returns to the start.
class SprintLoopDiagram extends StatelessWidget {
  const SprintLoopDiagram({
    required this.easy,
    this.sprint,
    this.rounds,
    super.key,
  });

  final String easy;

  /// Hard end of the lap. Empty for an easy-only loop such as zone 2.
  final String? sprint;
  final int? rounds;

  /// The capsule is a third as tall as the first drawing.
  static const double _height = 112;
  static const double _labelHeight = 52;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ink = palette.onSurface;
    final sprintInk = palette.rest;
    final effort = sprint;
    final easyStyle = TextStyle(
      fontFamily: AppFonts.display,
      fontSize: 15,
      height: 1.1,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      color: ink,
    );
    final sprintStyle = easyStyle.copyWith(color: sprintInk);
    const trackHeight = _height - _labelHeight;
    final capInset = 10 + trackHeight / 2;
    return SizedBox(
      height: _height,
      child: Column(
        children: <Widget>[
          SizedBox(
            height: _labelHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _Station(
                    label: easy,
                    style: easyStyle,
                    arrow: ink,
                  ),
                ),
                const Spacer(),
                if (effort != null)
                  Padding(
                    padding: EdgeInsets.only(right: capInset - 8),
                    child: _Station(
                      label: effort,
                      style: sprintStyle,
                      arrow: sprintInk,
                      align: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: CustomPaint(
              painter: _LoopPainter(
                ink: ink,
                sprint: effort == null ? null : sprintInk,
                surface: palette.surfaceLow,
              ),
              child: rounds == null
                  ? const SizedBox.expand()
                  : Center(
                      child: Text(
                        '$rounds×',
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 18,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                          color: ink,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Station extends StatelessWidget {
  const _Station({
    required this.label,
    required this.style,
    required this.arrow,
    this.align = TextAlign.start,
  });

  final String label;
  final TextStyle style;
  final Color arrow;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, textAlign: align, maxLines: 1, style: style),
        const SizedBox(height: 2),
        CustomPaint(
          size: const Size(12, 8),
          painter: _DownArrow(arrow),
        ),
      ],
    );
  }
}

class _DownArrow extends CustomPainter {
  const _DownArrow(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _DownArrow oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _LoopPainter extends CustomPainter {
  const _LoopPainter({
    required this.ink,
    required this.sprint,
    required this.surface,
  });

  final Color ink;

  /// Empty when the whole lap stays easy.
  final Color? sprint;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 10.0;
    final track = Rect.fromLTWH(inset, 2, size.width - inset * 2, size.height - 6);
    final radius = track.height / 2;
    final loop = Path()
      ..addRRect(RRect.fromRectAndRadius(track, Radius.circular(radius)));
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = ink.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = ink.withValues(alpha: 0.92);
    canvas.drawPath(loop, glow);
    canvas.drawPath(loop, line);

    final effort = sprint;
    if (effort != null) {
      final cap = Rect.fromCircle(
        center: Offset(track.right - radius, track.center.dy),
        radius: radius,
      );
      final redGlow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = effort.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      final red = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = effort;
      canvas.drawArc(cap, -math.pi / 2 - 0.35, math.pi + 0.7, false, redGlow);
      canvas.drawArc(cap, -math.pi / 2, math.pi, false, red);
    }

    _leftArrow(canvas, Offset(track.center.dx, track.bottom));
  }

  void _leftArrow(Canvas canvas, Offset onLine) {
    const length = 14.0;
    const wing = 6.0;
    final tip = onLine.translate(-length / 2, 0);
    canvas.drawCircle(onLine, 8, Paint()..color = surface);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx + length, tip.dy - wing)
      ..lineTo(tip.dx + length, tip.dy + wing)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = ink.withValues(alpha: 0.95),
    );
  }

  @override
  bool shouldRepaint(covariant _LoopPainter oldDelegate) {
    return oldDelegate.ink != ink ||
        oldDelegate.sprint != sprint ||
        oldDelegate.surface != surface;
  }
}
