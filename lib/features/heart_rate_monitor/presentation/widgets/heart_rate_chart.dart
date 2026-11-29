import 'dart:async';
import 'dart:ui' as ui;

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_chart_window.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:flutter/material.dart';

enum HeartRateChartStyle { normal, mask }

class HeartRateChart extends StatefulWidget {
  const HeartRateChart({
    required this.samples,
    required this.zones,
    this.startedAt,
    this.style = HeartRateChartStyle.normal,
    this.chartHeight,
    super.key,
  });

  final List<HeartRateMeasurement> samples;
  final HeartRateZoneScale zones;
  final DateTime? startedAt;
  final HeartRateChartStyle style;
  final double? chartHeight;

  static const double height = 220;

  @override
  State<HeartRateChart> createState() => _HeartRateChartState();
}

class _HeartRateChartState extends State<HeartRateChart> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(HeartRateChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  void _syncTicker() {
    final tracking = widget.startedAt != null;
    if (tracking && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        if (mounted) {
          setState(() => _now = DateTime.now());
        }
      });
      return;
    }
    if (!tracking) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.chartHeight ?? HeartRateChart.height,
      width: double.infinity,
      child: CustomPaint(
        painter: _HeartRateChartPainter(
          samples: widget.samples,
          zones: widget.zones,
          startedAt: widget.startedAt ?? _now,
          now: _now,
          mask: widget.style == HeartRateChartStyle.mask,
        ),
      ),
    );
  }
}

class _ZonePaint {
  const _ZonePaint({required this.label, required this.band});

  final Color label;
  final Color band;
}

const Map<int, _ZonePaint> _zonePaints = <int, _ZonePaint>{
  5: _ZonePaint(label: Color(0xFFE92F6F), band: Color(0xFF490A20)),
  4: _ZonePaint(label: Color(0xFFF8CA22), band: Color(0xFF4A3804)),
  3: _ZonePaint(label: Color(0xFF7AD138), band: Color(0xFF203C08)),
  2: _ZonePaint(label: Color(0xFF52D0EF), band: Color(0xFF123C48)),
  1: _ZonePaint(label: Color(0xFFCBD4D5), band: Color(0xFF3B3E3C)),
};

class _HeartRateChartPainter extends CustomPainter {
  const _HeartRateChartPainter({
    required this.samples,
    required this.zones,
    required this.startedAt,
    required this.now,
    required this.mask,
  });

  final List<HeartRateMeasurement> samples;
  final HeartRateZoneScale zones;
  final DateTime startedAt;
  final DateTime now;
  final bool mask;

  static const double _labelWidth = 28;
  static const Color _trace = Color(0xFFF7F7F7);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final plot = Rect.fromLTWH(
      _labelWidth,
      0,
      size.width - _labelWidth,
      size.height,
    );
    final low = zones.zone1.lowerBpm.toDouble();
    final high = zones.maxBpm.toDouble();

    double yOf(double bpm) {
      final span = high - low;
      final fraction = span <= 0 ? 0.0 : ((bpm - low) / span).clamp(0.0, 1.0);
      return plot.bottom - (fraction * plot.height);
    }

    for (final zone in zones.zones) {
      final paint = _zonePaints[zone.number]!;
      final top = yOf(zone.upperBpm.toDouble());
      final bottom = yOf(zone.lowerBpm.toDouble());
      if (mask) {
        canvas.drawRect(
          Rect.fromLTRB(0, top, plot.right, bottom),
          Paint()..color = paint.band,
        );
        continue;
      }
      canvas.drawRect(
        Rect.fromLTRB(0, top, _labelWidth, bottom),
        Paint()..color = paint.label,
      );
      canvas.drawRect(
        Rect.fromLTRB(plot.left, top, plot.right, bottom),
        Paint()..color = paint.band,
      );
      _paintLabel(
        canvas,
        zone.number,
        Rect.fromLTRB(0, top, _labelWidth, bottom),
      );
    }

    final window = HeartRateChartWindow.resolve(startedAt: startedAt, now: now);
    final trace = Path();
    var drawing = false;
    Offset? latest;
    for (final sample in samples) {
      final hidden =
          zones.zoneFor(sample.bpm) == null ||
          sample.timestamp.isBefore(window.start) ||
          sample.timestamp.isAfter(now);
      if (hidden) {
        drawing = false;
        continue;
      }
      final point = Offset(
        plot.left + (window.fraction(sample.timestamp) * plot.width),
        yOf(sample.bpm.toDouble()),
      );
      if (!drawing) {
        trace.moveTo(point.dx, point.dy);
        drawing = true;
      } else {
        trace.lineTo(point.dx, point.dy);
      }
      latest = point;
    }
    canvas.drawPath(
      trace,
      Paint()
        ..color = _trace
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    if (latest != null) {
      canvas.drawCircle(latest, 3, Paint()..color = _trace);
    }
  }

  void _paintLabel(Canvas canvas, int number, Rect bounds) {
    final painter = TextPainter(
      text: TextSpan(
        text: '$number',
        style: const TextStyle(color: Color(0xFF111111), fontSize: 14),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        bounds.left + (bounds.width - painter.width) / 2,
        bounds.top + (bounds.height - painter.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _HeartRateChartPainter oldDelegate) {
    return oldDelegate.now != now ||
        oldDelegate.startedAt != startedAt ||
        oldDelegate.mask != mask ||
        oldDelegate.zones.maxBpm != zones.maxBpm ||
        oldDelegate.samples.length != samples.length ||
        (samples.isNotEmpty &&
            (oldDelegate.samples.isEmpty ||
                oldDelegate.samples.last.timestamp != samples.last.timestamp ||
                oldDelegate.samples.last.bpm != samples.last.bpm));
  }
}
