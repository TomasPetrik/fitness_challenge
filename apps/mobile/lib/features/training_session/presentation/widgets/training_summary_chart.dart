import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Full-session chart: time across the bottom, bpm on the left, load on the right.
///
/// The plot itself matches the live EMOM chart: a short rounded block of muted
/// zone bands and a light trace. Labels stay outside that block.
class TrainingSummaryChart extends StatefulWidget {
  const TrainingSummaryChart({
    required this.samples,
    required this.zones,
    required this.startedAt,
    required this.endedAt,
    this.previous = const <HeartRateMeasurement>[],
    this.previousStartedAt,
    this.previousEndedAt,
    this.expanded = false,
    this.initialCursor,
    super.key,
  });

  final List<HeartRateMeasurement> samples;
  final HeartRateZoneScale zones;
  final DateTime startedAt;
  final DateTime endedAt;

  /// Heart-rate trace of the previous session of the same cardio type.
  final List<HeartRateMeasurement> previous;
  final DateTime? previousStartedAt;
  final DateTime? previousEndedAt;

  /// Fills the parent. The fullscreen page uses this.
  final bool expanded;

  /// Sample to highlight when the chart first appears.
  final int? initialCursor;

  /// Plot height on the detail screen. Labels sit in the padding around it.
  static const double height = 210;

  @override
  State<TrainingSummaryChart> createState() => _TrainingSummaryChartState();
}

class _TrainingSummaryChartState extends State<TrainingSummaryChart> {
  int? _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialCursor;
  }

  int? get _selectedIndex {
    final index = _index;
    if (index == null || widget.samples.isEmpty) {
      return null;
    }
    if (index >= widget.samples.length) {
      return widget.samples.length - 1;
    }
    return index;
  }

  void _seek(Offset local, Size size) {
    if (widget.samples.isEmpty) {
      return;
    }
    final plot = _Plot.of(size);
    if (plot.width <= 0) {
      return;
    }
    final fraction = ((local.dx - plot.left) / plot.width).clamp(0.0, 1.0);
    final target = widget.startedAt.add(
      Duration(microseconds: (_duration.inMicroseconds * fraction).round()),
    );
    var best = 0;
    var bestDelta = widget.samples.first.timestamp.difference(target).abs();
    for (var index = 1; index < widget.samples.length; index++) {
      final delta = widget.samples[index].timestamp.difference(target).abs();
      if (delta < bestDelta) {
        best = index;
        bestDelta = delta;
      }
    }
    setState(() => _index = best);
  }

  Duration get _duration {
    final span = widget.endedAt.difference(widget.startedAt);
    return span <= Duration.zero ? const Duration(seconds: 1) : span;
  }

  void _openFullScreen() {
    final index = _selectedIndex;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (BuildContext context) {
            return _FullScreenSummaryChart(
              samples: widget.samples,
              zones: widget.zones,
              startedAt: widget.startedAt,
              endedAt: widget.endedAt,
              previous: widget.previous,
              previousStartedAt: widget.previousStartedAt,
              previousEndedAt: widget.previousEndedAt,
              initialCursor: index,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final selected = _selectedIndex == null
        ? null
        : widget.samples[_selectedIndex!];
    final plot = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails details) {
            _seek(details.localPosition, size);
          },
          onHorizontalDragStart: (DragStartDetails details) {
            _seek(details.localPosition, size);
          },
          onHorizontalDragUpdate: (DragUpdateDetails details) {
            _seek(details.localPosition, size);
          },
          child: CustomPaint(
            painter: _TrainingSummaryPainter(
              samples: widget.samples,
              zones: widget.zones,
              startedAt: widget.startedAt,
              endedAt: widget.endedAt,
              previous: widget.previous,
              previousStartedAt: widget.previousStartedAt,
              previousEndedAt: widget.previousEndedAt,
              palette: palette,
              selected: selected,
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
    final toolbar = _ChartToolbar(
      sample: selected,
      startedAt: widget.startedAt,
      expanded: widget.expanded,
      onFullScreen: _openFullScreen,
    );
    final bool compared =
        widget.previous.isNotEmpty &&
        widget.previousStartedAt != null &&
        widget.previousEndedAt != null;
    return Column(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      children: <Widget>[
        toolbar,
        if (compared) const _ComparisonLegend(),
        if (widget.expanded)
          Expanded(child: plot)
        else
          SizedBox(
            height: TrainingSummaryChart.height,
            width: double.infinity,
            child: plot,
          ),
      ],
    );
  }
}

class _ChartToolbar extends StatelessWidget {
  const _ChartToolbar({
    required this.sample,
    required this.startedAt,
    required this.expanded,
    required this.onFullScreen,
  });

  final HeartRateMeasurement? sample;
  final DateTime startedAt;
  final bool expanded;
  final VoidCallback onFullScreen;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final shown = sample;
    return SizedBox(
      height: 40,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 188,
            child: Align(
              alignment: Alignment.centerLeft,
              child: shown == null
                  ? const SizedBox(width: 188, height: 24)
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.surfaceHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          '${_readoutClock(_elapsed(shown.timestamp, startedAt))} · ${_bpmSlot(shown.bpm)} ${l10n.bpm}',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: palette.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const <ui.FontFeature>[
                              ui.FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          const Spacer(),
          if (!expanded)
            IconButton(
              tooltip: l10n.chartFullScreen,
              onPressed: onFullScreen,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              icon: Icon(Icons.fullscreen, color: palette.onSurface),
            ),
        ],
      ),
    );
  }
}

class _ComparisonLegend extends StatelessWidget {
  const _ComparisonLegend();

  static const Color previous = Color(0xFFFF7A18);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: <Widget>[
          _LegendDot(color: previous.withValues(alpha: 0.85)),
          const SizedBox(width: 6),
          Text(l10n.performancePrevious, style: _legendStyle(palette)),
          const SizedBox(width: 12),
          _LegendDot(color: palette.rest),
          const SizedBox(width: 6),
          Text(l10n.performanceCurrent, style: _legendStyle(palette)),
        ],
      ),
    );
  }
}

TextStyle _legendStyle(AppPalette palette) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    height: 16 / 12,
    color: palette.onSurface,
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: const SizedBox.square(dimension: 8),
    );
  }
}

class _FullScreenSummaryChart extends StatefulWidget {
  const _FullScreenSummaryChart({
    required this.samples,
    required this.zones,
    required this.startedAt,
    required this.endedAt,
    required this.previous,
    required this.previousStartedAt,
    required this.previousEndedAt,
    required this.initialCursor,
  });

  final List<HeartRateMeasurement> samples;
  final HeartRateZoneScale zones;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<HeartRateMeasurement> previous;
  final DateTime? previousStartedAt;
  final DateTime? previousEndedAt;
  final int? initialCursor;

  @override
  State<_FullScreenSummaryChart> createState() =>
      _FullScreenSummaryChartState();
}

class _FullScreenSummaryChartState extends State<_FullScreenSummaryChart> {
  @override
  void initState() {
    super.initState();
    unawaited(AppOrientation.enterChart());
  }

  @override
  void dispose() {
    unawaited(AppOrientation.leaveChart());
    super.dispose();
  }

  /// Lock portrait before the detail screen underneath is visible again.
  void _leave() {
    unawaited(AppOrientation.leaveChart());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
          child: Column(
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  tooltip: context.l10n.chartClose,
                  onPressed: _leave,
                  icon: Icon(Icons.close, color: palette.onSurface),
                ),
              ),
              Expanded(
                child: TrainingSummaryChart(
                  samples: widget.samples,
                  zones: widget.zones,
                  startedAt: widget.startedAt,
                  endedAt: widget.endedAt,
                  previous: widget.previous,
                  previousStartedAt: widget.previousStartedAt,
                  previousEndedAt: widget.previousEndedAt,
                  expanded: true,
                  initialCursor: widget.initialCursor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Plot {
  static const double left = 36;
  static const double right = 32;
  static const double top = 22;
  static const double bottom = 28;
  static const double radius = 8;

  static Rect of(Size size) {
    return Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
  }
}

class _TrainingSummaryPainter extends CustomPainter {
  const _TrainingSummaryPainter({
    required this.samples,
    required this.zones,
    required this.startedAt,
    required this.endedAt,
    required this.previous,
    required this.previousStartedAt,
    required this.previousEndedAt,
    required this.palette,
    required this.selected,
  });

  final List<HeartRateMeasurement> samples;
  final HeartRateZoneScale zones;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<HeartRateMeasurement> previous;
  final DateTime? previousStartedAt;
  final DateTime? previousEndedAt;
  final AppPalette palette;
  final HeartRateMeasurement? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = _Plot.of(size);
    if (plot.width <= 0 || plot.height <= 0) {
      return;
    }
    final bool compared = previous.isNotEmpty;
    final List<HeartRateMeasurement> ranged = compared
        ? <HeartRateMeasurement>[...samples, ...previous]
        : samples;
    final lowest = ranged.isEmpty
        ? zones.zone1.lowerBpm
        : ranged
              .map((HeartRateMeasurement sample) => sample.bpm)
              .reduce(math.min);
    final plotMin = math.min(zones.zone1.lowerBpm, lowest).toDouble();
    var plotMax = zones.maxBpm.toDouble();
    if (compared) {
      final int highest = ranged
          .map((HeartRateMeasurement sample) => sample.bpm)
          .reduce(math.max);
      plotMax = math.max(plotMax, highest.toDouble());
    }

    double yOf(double bpm) {
      final span = plotMax - plotMin;
      final fraction = span <= 0
          ? 0.0
          : ((bpm - plotMin) / span).clamp(0.0, 1.0);
      return plot.bottom - (fraction * plot.height);
    }

    final rounded = RRect.fromRectAndRadius(
      plot,
      const Radius.circular(_Plot.radius),
    );
    canvas.save();
    canvas.clipRRect(rounded);
    canvas.drawRect(plot, Paint()..color = palette.canvas);
    for (final zone in zones.zones) {
      canvas.drawRect(
        Rect.fromLTRB(
          plot.left,
          yOf(zone.upperBpm.toDouble()),
          plot.right,
          yOf(zone.lowerBpm.toDouble()),
        ),
        Paint()..color = palette.zoneBand(zone.number),
      );
    }
    final DateTime? earlierStart = previousStartedAt;
    final DateTime? earlierEnd = previousEndedAt;
    if (previous.isNotEmpty && earlierStart != null && earlierEnd != null) {
      _paintTrace(
        canvas,
        plot,
        yOf,
        previous,
        earlierStart,
        earlierEnd,
        _ComparisonLegend.previous.withValues(alpha: 0.72),
      );
    }
    _paintTrace(canvas, plot, yOf, samples, startedAt, endedAt, palette.rest);
    final cursor = selected;
    if (cursor != null) {
      _paintCursor(canvas, plot, yOf, cursor);
    }
    canvas.restore();

    _paintAxisLabels(canvas, plot, yOf);
    _paintTimeLabels(canvas, plot);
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
      final label = _chartClock(duration * fraction);
      final painter = _painter(label);
      final x = plot.left + (plot.width * fraction) - (painter.width / 2);
      painter.paint(canvas, Offset(x, plot.bottom + 6));
    }
  }

  void _paintTrace(
    Canvas canvas,
    Rect plot,
    double Function(double) yOf,
    List<HeartRateMeasurement> series,
    DateTime origin,
    DateTime end,
    Color color,
  ) {
    if (series.isEmpty) {
      return;
    }
    final Duration span = end.difference(origin);
    final int durationMicros = math.max(
      1,
      (span <= Duration.zero ? const Duration(seconds: 1) : span)
          .inMicroseconds,
    );
    final path = Path();
    for (var index = 0; index < series.length; index++) {
      final sample = series[index];
      final elapsed = sample.timestamp.difference(origin).inMicroseconds;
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
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintCursor(
    Canvas canvas,
    Rect plot,
    double Function(double) yOf,
    HeartRateMeasurement sample,
  ) {
    final durationMicros = math.max(1, _duration.inMicroseconds);
    final elapsed = sample.timestamp.difference(startedAt).inMicroseconds;
    final x =
        plot.left + (elapsed / durationMicros).clamp(0.0, 1.0) * plot.width;
    final y = yOf(sample.bpm.toDouble());
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = palette.onSurface
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(Offset(x, y), 4, Paint()..color = palette.rest);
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
        style: TextStyle(
          fontFamily: AppFonts.body,
          color: palette.onSurface,
          fontSize: 11,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
  }

  @override
  bool shouldRepaint(covariant _TrainingSummaryPainter oldDelegate) {
    return oldDelegate.endedAt != endedAt ||
        oldDelegate.startedAt != startedAt ||
        oldDelegate.zones.maxBpm != zones.maxBpm ||
        oldDelegate.samples.length != samples.length ||
        oldDelegate.previous.length != previous.length ||
        oldDelegate.previousStartedAt != previousStartedAt ||
        oldDelegate.selected?.timestamp != selected?.timestamp ||
        oldDelegate.selected?.bpm != selected?.bpm ||
        oldDelegate.palette.brightness != palette.brightness;
  }
}

Duration _elapsed(DateTime timestamp, DateTime startedAt) {
  final span = timestamp.difference(startedAt);
  return span.isNegative ? Duration.zero : span;
}

/// Three columns, padded with a figure space, so 99 and 128 occupy the same width.
String _bpmSlot(int bpm) {
  final text = '$bpm';
  if (text.length >= 3) {
    return text;
  }
  return '${'\u2007' * (3 - text.length)}$text';
}

/// Hours stay two digits so the readout width does not change while scrubbing.
String _readoutClock(Duration duration) {
  final hours = duration.inHours.toString().padLeft(2, '0');
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

String _chartClock(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}
