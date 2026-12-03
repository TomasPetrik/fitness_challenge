import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Yellow crown from the premium mark. The word PREMIUM is not part of it.
class PremiumCrown extends StatelessWidget {
  const PremiumCrown({super.key, this.size = 28});

  final double size;

  static const Color _ink = Color(0xFF2C2C2C);

  @override
  Widget build(BuildContext context) {
    final Color gold = AppPalette.of(context).amber;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      size: Size.square(size),
      painter: _PremiumCrownPainter(
        fill: gold,
        stroke: dark ? gold : _ink,
        detail: _ink,
      ),
    );
  }
}

class _PremiumCrownPainter extends CustomPainter {
  const _PremiumCrownPainter({
    required this.fill,
    required this.stroke,
    required this.detail,
  });

  final Color fill;
  final Color stroke;
  final Color detail;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final double strokeWidth = s * 0.055;
    Offset p(double x, double y) => Offset(x * s, y * s);

    final Path body = Path()
      ..moveTo(p(0.10, 0.86).dx, p(0.10, 0.86).dy)
      ..lineTo(p(0.90, 0.86).dx, p(0.90, 0.86).dy)
      ..lineTo(p(0.90, 0.50).dx, p(0.90, 0.50).dy)
      ..lineTo(p(0.74, 0.50).dx, p(0.74, 0.50).dy)
      ..lineTo(p(0.80, 0.30).dx, p(0.80, 0.30).dy)
      ..lineTo(p(0.64, 0.52).dx, p(0.64, 0.52).dy)
      ..lineTo(p(0.50, 0.22).dx, p(0.50, 0.22).dy)
      ..lineTo(p(0.36, 0.52).dx, p(0.36, 0.52).dy)
      ..lineTo(p(0.20, 0.30).dx, p(0.20, 0.30).dy)
      ..lineTo(p(0.26, 0.50).dx, p(0.26, 0.50).dy)
      ..lineTo(p(0.10, 0.50).dx, p(0.10, 0.50).dy)
      ..close();

    final Paint fillPaint = Paint()
      ..color = fill
      ..style = PaintingStyle.fill;
    final Paint outline = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final Paint marksPaint = Paint()
      ..color = detail
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(body, fillPaint);

    const List<(double, double)> tips = <(double, double)>[
      (0.20, 0.24),
      (0.50, 0.15),
      (0.80, 0.24),
    ];
    final double radius = s * 0.075;
    for (final (double x, double y) in tips) {
      canvas.drawCircle(p(x, y), radius, fillPaint);
    }

    canvas.drawPath(body, outline);
    for (final (double x, double y) in tips) {
      canvas.drawCircle(p(x, y), radius, outline);
    }

    final Path marks = Path()
      ..moveTo(p(0.28, 0.68).dx, p(0.28, 0.68).dy)
      ..lineTo(p(0.42, 0.68).dx, p(0.42, 0.68).dy)
      ..moveTo(p(0.22, 0.76).dx, p(0.22, 0.76).dy)
      ..lineTo(p(0.78, 0.76).dx, p(0.78, 0.76).dy);
    canvas.drawPath(marks, marksPaint);
  }

  @override
  bool shouldRepaint(covariant _PremiumCrownPainter oldDelegate) {
    return oldDelegate.fill != fill ||
        oldDelegate.stroke != stroke ||
        oldDelegate.detail != detail;
  }
}
