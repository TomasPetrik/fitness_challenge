import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:flutter/material.dart';

/// Full-session chart: time across the bottom, bpm on the left, load on the right.
class TrainingSummaryChart extends StatelessWidget {
  const TrainingSummaryChart({
    required this.samples,
    required this.zones,
    required this.startedAt,
    required this.endedAt,
    super.key,
  });

  final List<HeartRateMeasurement> samples;
  final HeartRateZoneScale zones;
  final DateTime startedAt;
  final DateTime endedAt;

  static const double height = 280;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceLow,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _TrainingSummaryPainter(
            samples: samples,
            zones: zones,
            startedAt: startedAt,
            endedAt: endedAt,
          ),
        ),
      ),
    );
  }
}

class _TrainingSummaryPainter extends CustomPainter {
  const _TrainingSummaryPainter({
    required this.samples,
    required this.zones,
    required this.startedAt,
    required this.endedAt,
  });

  final List<HeartRateMeasurement> samples;
  final HeartRateZoneScale zones;
  final DateTime startedAt;
  final DateTime endedAt;

  static const double _left = 36;
  static const double _right = 32;
  static const double _top = 22;
  static const double _bottom = 28;
  static const Color _trace = AppColors.rest;
  static const Color _axis = AppColors.onSurface;

  static const Map<int, Color> _bands = <int, Color>{
    5: Color(0xFFE92F6F),
    4: Color(0xFFF8CA22),
    3: Color(0xFF7AD138),
    2: Color(0xFF52D0EF),
    1: Color(0xFFCBD4D5),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      _left,
      _top,
      size.width - _right,
      size.height - _bottom,
    );
    final lowest = samples.isEmpty
        ? zones.zone1.lowerBpm
        : samples
              .map((HeartRateMeasurement sample) => sample.bpm)
              .reduce(math.min);
    final plotMin = math.min(zones.zone1.lowerBpm, lowest).toDouble();
    final plotMax = zones.maxBpm.toDouble();

    double yOf(double bpm) {
      final span = plotMax - plotMin;
      final fraction = span <= 0
          ? 0.0
          : ((bpm - plotMin) / span).clamp(0.0, 1.0);
      return plot.bottom - (fraction * plot.height);
    }

    for (final zone in zones.zones) {
      canvas.drawRect(
        Rect.fromLTRB(
          plot.left,
          yOf(zone.upperBpm.toDouble()),
          plot.right,
          yOf(zone.lowerBpm.toDouble()),
        ),
        Paint()..color = _bands[zone.number]!,
      );
    }

    _paintAxisLabels(canvas, plot, yOf);
    _paintTimeLabels(canvas, plot);
    _paintTrace(canvas, plot, yOf);
  }

  void _paintAxisLabels(Canvas canvas, Rect plot, double Function(double) yOf) {
    _text(canvas, 'bpm', const Offset(0, 2));
    _text(canvas, '%', Offset(plot.right + 4, 2));
    for (final zone in zones.zones) {
      final y = yOf(zone.upperBpm.toDouble());
      _text(canvas, '${zone.upperBpm}', Offset(0, y - 7));
      final percent = 50 + (zone.number * 10);
      _text(canvas, '$percent', Offset(plot.right + 4, y - 7));
    }
    final floorY = yOf(zones.zone1.lowerBpm.toDouble());
    _text(canvas, '${zones.zone1.lowerBpm}', Offset(0, floorY - 7));
    _text(canvas, '50', Offset(plot.right + 4, floorY - 7));
  }

  void _paintTimeLabels(Canvas canvas, Rect plot) {
    final duration = _duration;
    for (final step in <int>[0, 1, 2, 3, 4]) {
      final fraction = step / 4;
      final label = _clock(duration * fraction);
      final painter = _painter(label);
      final x = plot.left + (plot.width * fraction) - (painter.width / 2);
      painter.paint(canvas, Offset(x, plot.bottom + 6));
    }
  }

  void _paintTrace(Canvas canvas, Rect plot, double Function(double) yOf) {
    if (samples.isEmpty) {
      return;
    }
    final durationMicros = math.max(1, _duration.inMicroseconds);
    final path = Path();
    for (var index = 0; index < samples.length; index++) {
      final sample = samples[index];
      final elapsed = sample.timestamp.difference(startedAt).inMicroseconds;
      final x =
          plot.left + (elapsed / durationMicros).clamp(0.0, 1.0) * plot.width;
      final y = yOf(sample.bpm.toDouble());
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _trace
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  Duration get _duration {
    final span = endedAt.difference(startedAt);
    return span <= Duration.zero ? const Duration(seconds: 1) : span;
  }

  void _text(Canvas canvas, String value, Offset offset) {
    final painter = _painter(value);
    painter.paint(canvas, offset);
  }

  TextPainter _painter(String value) {
    return TextPainter(
      text: TextSpan(
        text: value,
        style: const TextStyle(color: _axis, fontSize: 11),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
  }

  String _clock(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  bool shouldRepaint(covariant _TrainingSummaryPainter oldDelegate) {
    return oldDelegate.endedAt != endedAt ||
        oldDelegate.startedAt != startedAt ||
        oldDelegate.zones.maxBpm != zones.maxBpm ||
        oldDelegate.samples.length != samples.length;
  }
}
