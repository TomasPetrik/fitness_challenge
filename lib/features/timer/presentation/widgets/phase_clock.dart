import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Remaining time inside a ring that fills with the current phase.
///
/// The ring is always two thirds of the screen width. The time uses one
/// fixed size, so a short reading does not grow and a longer one does not shrink.
class PhaseClock extends StatelessWidget {
  const PhaseClock({
    required this.time,
    required this.progress,
    required this.color,
    this.actions,
    super.key,
  });

  final String time;
  final double progress;
  final Color color;
  final Widget? actions;

  static const TextStyle timeStyle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 64,
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: -1.28,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    color: AppColors.onSurface,
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final diameter = MediaQuery.sizeOf(context).width * 2 / 3;
    return Center(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: CustomPaint(
          painter: _PhaseRingPainter(
            progress: progress,
            color: color,
            track: palette.ringTrack,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  time,
                  maxLines: 1,
                  style: timeStyle.copyWith(color: palette.onSurface),
                ),
                if (actions != null) ...<Widget>[
                  const SizedBox(height: 4),
                  actions!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhaseRingPainter extends CustomPainter {
  const _PhaseRingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final radius = (size.shortestSide - stroke) / 2;
    final center = size.center(Offset.zero);
    final rail = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawCircle(center, radius, rail);
    final sweep = progress.clamp(0, 1) * math.pi * 2;
    if (sweep <= 0) {
      return;
    }
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _PhaseRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.track != track;
  }
}
