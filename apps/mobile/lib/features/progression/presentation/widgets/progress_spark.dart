import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/presentation/progress_text.dart';
import 'package:fitness_challenge/features/progression/presentation/widgets/progression_chart.dart';
import 'package:flutter/material.dart';

/// A small line without axes. Each one has its own scale, so a pull-up is not
/// flat next to a deadlift. The pale area is the plan of the same trainings.
class ProgressSpark extends StatelessWidget {
  const ProgressSpark({required this.metric, required this.color, super.key});

  final ProgressMetric metric;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _SparkPainter(
          topic: metric.topic,
          points: metric.points,
          color: color,
          palette: AppPalette.of(context),
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({
    required this.topic,
    required this.points,
    required this.color,
    required this.palette,
  });

  final ProgressTopic topic;
  final List<ProgressPoint> points;
  final Color color;
  final AppPalette palette;

  static const double _inset = 5;

  @override
  void paint(Canvas canvas, Size size) {
    var low = points.first.value;
    var high = low;
    for (final ProgressPoint point in points) {
      final ProgressTarget? target = point.target;
      low = math.min(low, math.min(point.value, target?.low ?? low));
      high = math.max(high, math.max(point.value, target?.high ?? high));
    }
    final double missing = smallestSpan(topic, high) - (high - low);
    if (missing > 0) {
      low -= missing / 2;
      high += missing / 2;
    }
    final double width = size.width - 2 * _inset;
    final double height = size.height - 2 * _inset;
    Offset at(int index, double value) {
      final double x = points.length == 1 ? 1 : index / (points.length - 1);
      final double y = high <= low ? 0.5 : (value - low) / (high - low);
      return Offset(_inset + x * width, _inset + (1 - y) * height);
    }

    _bands(canvas, at);
    final List<Offset> line = <Offset>[
      for (final (int index, ProgressPoint point) in points.indexed)
        at(index, point.value),
    ];
    canvas.drawPath(
      smoothLine(line),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(line.last, 5, Paint()..color = palette.canvas);
    canvas.drawCircle(line.last, 3.5, Paint()..color = color);
  }

  /// Trainings in a row that have a plan share one area.
  void _bands(Canvas canvas, Offset Function(int index, double value) at) {
    var from = 0;
    while (from < points.length) {
      var to = from;
      while (to < points.length && points[to].target != null) {
        to++;
      }
      if (to - from > 1) {
        paintBand(
          canvas,
          <Offset>[
            for (var index = from; index < to; index++)
              at(index, points[index].target!.high),
          ],
          <Offset>[
            for (var index = from; index < to; index++)
              at(index, points[index].target!.low),
          ],
          palette,
          strokeWidth: 1,
        );
      }
      from = to + 1;
    }
  }

  @override
  bool shouldRepaint(_SparkPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.color != color ||
        oldDelegate.palette != palette;
  }
}
