import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/chart_section.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Heart rate of the whole training, with its title.
class HeartRateChart extends StatelessWidget {
  const HeartRateChart({
    required this.samples,
    required this.zones,
    required this.startedAt,
    required this.endedAt,
    this.previous = const <HeartRateMeasurement>[],
    this.previousStartedAt,
    this.previousEndedAt,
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool compared =
        previous.isNotEmpty &&
        previousStartedAt != null &&
        previousEndedAt != null;
    return ChartSection(
      title: l10n.detailHeartCourse,
      legend: <ChartLegendEntry>[
        if (compared) ...<ChartLegendEntry>[
          ChartLegendEntry(
            color: AppPalette.of(context).rest,
            label: l10n.performanceCurrent,
          ),
          ChartLegendEntry.previous(context),
        ],
      ],
      plot: (BuildContext context, {required bool expanded}) =>
          TrainingSummaryChart(
            samples: samples,
            zones: zones,
            startedAt: startedAt,
            endedAt: endedAt,
            previous: previous,
            previousStartedAt: previousStartedAt,
            previousEndedAt: previousEndedAt,
            expanded: expanded,
          ),
    );
  }
}

/// Full-session chart: time across the bottom, bpm on the left, load on the right.
///
/// The plot itself matches the live EMOM chart: a short rounded block of muted
/// zone bands and a light trace. Labels stay outside that block.
class TrainingSummaryChart extends StatelessWidget {
  const TrainingSummaryChart({
    required this.samples,
    required this.zones,
    required this.startedAt,
    required this.endedAt,
    this.previous = const <HeartRateMeasurement>[],
    this.previousStartedAt,
    this.previousEndedAt,
    this.expanded = false,
    this.dragsCursor = true,
    super.key,
  });

  final List<HeartRateMeasurement> samples;
  final HeartRateZoneScale zones;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<HeartRateMeasurement> previous;
  final DateTime? previousStartedAt;
  final DateTime? previousEndedAt;

  /// Fills the parent. The fullscreen page uses this.
  final bool expanded;

  /// See [ChartScrubber.dragsCursor].
  final bool dragsCursor;

  /// How far the bubble with the value reaches above the chart.
  static const double bubbleRoom = 16;

  ChartFigures _figures(AppLocalizations l10n) {
    var highest = 0;
    for (final (int index, HeartRateMeasurement sample) in samples.indexed) {
      if (sample.bpm > samples[highest].bpm) {
        highest = index;
      }
    }
    return ChartFigures(
      initialIndex: highest,
      of: (int index) {
        final HeartRateMeasurement sample = samples[index];
        return <ChartFigure>[
          ChartFigure(
            label: l10n.progressionTime,
            value: _chartClock(_elapsed(sample.timestamp, startedAt)),
            widest: const <String>['0:00:00'],
          ),
          ChartFigure(
            label: l10n.progressionHeart,
            value: '${sample.bpm} ${l10n.bpm}',
            widest: <String>['000 ${l10n.bpm}'],
          ),
          ChartFigure(
            label: l10n.chartOfMaximum,
            value: '${(sample.bpm / zones.maxBpm * 100).round()} %',
            widest: const <String>['000 %'],
          ),
          ChartFigure(
            label: l10n.chartZone,
            value: '${zones.zoneFor(sample.bpm)?.number ?? '--'}',
          ),
        ];
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget plot = ChartScrubber(
      count: samples.length,
      dragsCursor: dragsCursor,
      xOf: (int index, Size size) => TimeChart.x(
        _plotOf(size),
        samples[index].timestamp.difference(startedAt),
        TimeChart.span(startedAt, endedAt),
      ),
      readoutOf: (int index) => ChartReadout.oneLine(
        label: _chartClock(_elapsed(samples[index].timestamp, startedAt)),
        value: '${samples[index].bpm} ${context.l10n.bpm}',
      ),
      figures: expanded && samples.isNotEmpty ? _figures(context.l10n) : null,
      builder: (BuildContext context, int? selected) => CustomPaint(
        painter: _TrainingSummaryPainter(
          samples: samples,
          zones: zones,
          startedAt: startedAt,
          endedAt: endedAt,
          previous: previous,
          previousStartedAt: previousStartedAt,
          previousEndedAt: previousEndedAt,
          palette: AppPalette.of(context),
          selected: selected == null ? null : samples[selected],
        ),
      ),
    );
    return expanded ? plot : SizedBox(height: TimeChart.height, child: plot);
  }
}

/// The load in percent has its own axis on the right.
Rect _plotOf(Size size) => TimeChart.plotOf(size, right: 28);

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
    final plot = _plotOf(size);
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

    canvas.save();
    canvas.clipRRect(TimeChart.frameOf(plot));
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
        previousCurveColor(palette),
      );
    }
    _paintTrace(canvas, plot, yOf, samples, startedAt, endedAt, palette.rest);
    canvas.restore();
    final cursor = selected;
    if (cursor != null) {
      _paintCursor(canvas, plot, yOf, cursor);
    }

    _paintAxisLabels(canvas, plot, yOf);
    TimeChart.paintTimes(canvas, plot, palette, <String>[
      for (final int step in const <int>[0, 1, 2, 3, 4])
        _chartClock(_duration * (step / 4)),
    ], width: size.width);
  }

  void _paintAxisLabels(Canvas canvas, Rect plot, double Function(double) yOf) {
    TimeChart.paintUnit(canvas, plot, palette, 'bpm');
    TimeChart.paintUnit(canvas, plot, palette, '%', atRight: true);
    for (final (int bpm, int percent) in <(int, int)>[
      (zones.zone1.lowerBpm, 50),
      for (final zone in zones.zones) (zone.upperBpm, 50 + zone.number * 10),
    ]) {
      final double y = yOf(bpm.toDouble());
      TimeChart.paintValue(canvas, plot, palette, '$bpm', y: y);
      TimeChart.paintValue(
        canvas,
        plot,
        palette,
        '$percent',
        y: y,
        atRight: true,
      );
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
    final Duration span = TimeChart.span(origin, end);
    final path = Path();
    for (var index = 0; index < series.length; index++) {
      final sample = series[index];
      final x = TimeChart.x(plot, sample.timestamp.difference(origin), span);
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
    final x = TimeChart.x(
      plot,
      sample.timestamp.difference(startedAt),
      _duration,
    );
    final y = yOf(sample.bpm.toDouble());
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = palette.onSurface
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(Offset(x, y), 6, Paint()..color = palette.onSurface);
    canvas.drawCircle(Offset(x, y), 4, Paint()..color = palette.rest);
  }

  Duration get _duration => TimeChart.span(startedAt, endedAt);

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

String _chartClock(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}
