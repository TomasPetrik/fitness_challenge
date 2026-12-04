import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// One dot on a progression line.
class ProgressionDot {
  const ProgressionDot({
    required this.at,
    required this.value,
    required this.valueLabel,
    required this.dateLabel,
  });

  final DateTime at;
  final double value;
  final String valueLabel;
  final String dateLabel;
}

/// One exercise or measure drawn across repeated sessions.
class ProgressionLine {
  const ProgressionLine({
    required this.color,
    required this.dots,
    this.strokeWidth = 2.5,
    this.dotRadius = 4,
  });

  final Color color;
  final List<ProgressionDot> dots;
  final double strokeWidth;
  final double dotRadius;
}

/// Time on the horizontal axis, one line per exercise or measure.
class ProgressionChart extends StatelessWidget {
  const ProgressionChart({
    required this.lines,
    required this.dateColor,
    this.expand = false,
    super.key,
  });

  final List<ProgressionLine> lines;
  final Color dateColor;

  /// Fills the parent. The full-screen page uses this.
  final bool expand;

  static const double height = 196;

  @override
  Widget build(BuildContext context) {
    final bool showValues = lines.every(
      (ProgressionLine line) => line.dots.length <= 6,
    );
    final Widget paint = CustomPaint(
      painter: _ProgressPainter(
        lines: lines,
        dateColor: dateColor,
        showValues: showValues,
      ),
      child: const SizedBox.expand(),
    );
    if (expand) {
      return paint;
    }
    return SizedBox(height: height, width: double.infinity, child: paint);
  }
}

class _ProgressPainter extends CustomPainter {
  const _ProgressPainter({
    required this.lines,
    required this.dateColor,
    required this.showValues,
  });

  final List<ProgressionLine> lines;
  final Color dateColor;
  final bool showValues;

  static const double _top = 18;
  static const double _bottom = 22;
  static const double _side = 16;

  @override
  void paint(Canvas canvas, Size size) {
    if (lines.isEmpty || size.width <= 0 || size.height <= 0) {
      return;
    }
    final double plotHeight = size.height - _top - _bottom;
    final double plotWidth = size.width - _side * 2;
    if (plotHeight <= 0 || plotWidth <= 0) {
      return;
    }
    DateTime? first;
    DateTime? last;
    var peak = 0.0;
    for (final ProgressionLine line in lines) {
      for (final ProgressionDot dot in line.dots) {
        if (first == null || dot.at.isBefore(first)) {
          first = dot.at;
        }
        if (last == null || dot.at.isAfter(last)) {
          last = dot.at;
        }
        if (dot.value > peak) {
          peak = dot.value;
        }
      }
    }
    if (first == null || last == null) {
      return;
    }
    if (peak <= 0) {
      peak = 1;
    }
    final int span = last.difference(first).inMicroseconds;
    final double ceiling = peak * 1.18;
    Offset at(DateTime when, double value) {
      final double t = span == 0
          ? 0.5
          : when.difference(first!).inMicroseconds / span;
      final double y = _top + (1 - (value / ceiling)) * plotHeight;
      return Offset(_side + t * plotWidth, y);
    }

    final double floor = _top + plotHeight;
    canvas.drawLine(
      Offset(_side, floor),
      Offset(size.width - _side, floor),
      Paint()
        ..color = dateColor.withValues(alpha: 0.45)
        ..strokeWidth = 1,
    );

    final Set<int> dated = <int>{};
    for (final ProgressionLine line in lines) {
      if (line.dots.isEmpty) {
        continue;
      }
      final Paint stroke = Paint()
        ..color = line.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = line.strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      if (line.dots.length > 1) {
        final Offset start = at(line.dots.first.at, line.dots.first.value);
        final Path path = Path()..moveTo(start.dx, start.dy);
        for (var index = 1; index < line.dots.length; index++) {
          final Offset point = at(line.dots[index].at, line.dots[index].value);
          path.lineTo(point.dx, point.dy);
        }
        canvas.drawPath(path, stroke);
      }
      final Paint fill = Paint()..color = line.color;
      for (final ProgressionDot dot in line.dots) {
        final Offset point = at(dot.at, dot.value);
        canvas.drawCircle(point, line.dotRadius, fill);
        if (showValues) {
          _text(
            canvas,
            dot.valueLabel,
            point + const Offset(0, -14),
            line.color,
            size.width,
            centered: true,
            above: true,
          );
        }
        if (dot.dateLabel.isNotEmpty &&
            dated.add(dot.at.millisecondsSinceEpoch)) {
          _text(
            canvas,
            dot.dateLabel,
            Offset(point.dx, floor + 4),
            dateColor,
            size.width,
            centered: true,
            above: false,
          );
        }
      }
    }
  }

  void _text(
    Canvas canvas,
    String label,
    Offset anchor,
    Color color,
    double width, {
    required bool centered,
    required bool above,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: AppFonts.body,
          fontSize: above ? 11 : 10,
          height: 1,
          fontWeight: above ? FontWeight.w700 : FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: width);
    var dx = centered ? anchor.dx - painter.width / 2 : anchor.dx;
    if (dx < 0) {
      dx = 0;
    }
    if (dx + painter.width > width) {
      dx = width - painter.width;
    }
    painter.paint(canvas, Offset(dx, anchor.dy));
  }

  @override
  bool shouldRepaint(covariant _ProgressPainter oldDelegate) {
    if (oldDelegate.dateColor != dateColor ||
        oldDelegate.showValues != showValues ||
        oldDelegate.lines.length != lines.length) {
      return true;
    }
    for (var index = 0; index < lines.length; index++) {
      final ProgressionLine previous = oldDelegate.lines[index];
      final ProgressionLine next = lines[index];
      if (previous.color != next.color ||
          previous.dots.length != next.dots.length) {
        return true;
      }
      for (var dot = 0; dot < next.dots.length; dot++) {
        if (previous.dots[dot].value != next.dots[dot].value ||
            previous.dots[dot].at != next.dots[dot].at) {
          return true;
        }
      }
    }
    return false;
  }
}

/// Same hue as the protocol mark, spread so several lines stay distinct.
Color progressionLineColor(
  Color mark,
  int index,
  int count,
  Brightness brightness,
) {
  if (count <= 1) {
    return mark;
  }
  final HSLColor hsl = HSLColor.fromColor(mark);
  final double t = index / (count - 1);
  final bool night = brightness == Brightness.dark;
  final double lightness = (night ? 0.46 : 0.34) + (night ? 0.26 : 0.18) * t;
  return hsl.withLightness(lightness.clamp(0.32, 0.78)).toColor();
}
