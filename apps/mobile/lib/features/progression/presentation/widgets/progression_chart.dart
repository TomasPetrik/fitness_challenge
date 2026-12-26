import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/chart_section.dart';
import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/presentation/progress_text.dart';
import 'package:flutter/material.dart';

/// Horizontal place of session [index] among [count] sessions.
///
/// The first session sits on the left edge. Up to eight sessions then step
/// by 12.5% of the width. More than eight share the width in equal steps
/// and the last session sits on the right edge.
double progressionFraction(int index, int count) {
  if (count <= 1) {
    return 0;
  }
  return count <= 8 ? index / 8 : index / (count - 1);
}

/// Maximum from the test at the start of the program.
Color testedMaxColor(AppPalette palette) => palette.amber;

/// One or two lines across the trainings, over the plan of the program.
///
/// With a plan the horizontal axis is the calendar of the whole program, so
/// the way still ahead is visible. Without one, trainings follow each other.
class ProgressionChart extends StatelessWidget {
  const ProgressionChart({
    required this.lines,
    required this.colors,
    required this.text,
    required this.expanded,
    super.key,
  });

  /// The first line has the plan. A second one shares its scale.
  final List<ProgressMetric> lines;
  final List<Color> colors;
  final ProgressText text;
  final bool expanded;

  ProgressMetric get _main => lines.first;

  String _valueAt(int index) {
    final String values = <String>[
      for (final ProgressMetric line in lines)
        text.value(line.topic, line.points[index].value),
    ].join(' → ');
    final String unit = text.unit(_main);
    return unit.isEmpty ? values : '$values $unit';
  }

  List<ChartFigure> _figures(int index) {
    final ProgressPoint point = _main.points[index];
    final ProgressTarget? target = point.target;
    return <ChartFigure>[
      ChartFigure(label: text.date(point.at), value: _valueAt(index)),
      if (target != null)
        ChartFigure(
          label: text.l10n.progressPlanRange,
          value: text.range(_main.topic, target),
        ),
      if (text.sets(point) case final String sets)
        ChartFigure(label: text.l10n.progressionRepetitions, value: sets),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final _Axis axis = _Axis(_main);
    final Widget plot = ChartScrubber(
      count: _main.points.length,
      xOf: (int index, Size size) =>
          axis.x(TimeChart.plotOf(size), _main.points[index].at),
      readoutOf: (int index) => ChartReadout(
        label: text.date(_main.points[index].at),
        value: _valueAt(index),
      ),
      figures: expanded
          ? ChartFigures(initialIndex: _main.points.length - 1, of: _figures)
          : null,
      builder: (BuildContext context, int? selected) => CustomPaint(
        painter: _ProgressPainter(
          lines: lines,
          colors: colors,
          axis: axis,
          text: text,
          palette: AppPalette.of(context),
          selected: selected,
        ),
      ),
    );
    return expanded ? plot : SizedBox(height: TimeChart.height, child: plot);
  }
}

/// Places trainings from left to right.
final class _Axis {
  _Axis(ProgressMetric metric)
    : _days = metric.band.isEmpty
          ? null
          : (
              from: _earlier(metric.points.first.at, metric.band.first.at),
              to: _later(metric.points.last.at, metric.band.last.at),
            ),
      _order = <DateTime>[
        for (final ProgressPoint point in metric.points) point.at,
      ];

  static const double _inset = 8;

  final ({DateTime from, DateTime to})? _days;
  final List<DateTime> _order;

  static DateTime _earlier(DateTime a, DateTime b) => a.isBefore(b) ? a : b;
  static DateTime _later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

  double x(Rect plot, DateTime at) {
    final ({DateTime from, DateTime to})? days = _days;
    final double fraction;
    if (days == null) {
      final int index = _order.indexOf(at);
      fraction = _order.length == 1
          ? 0.5
          : progressionFraction(index < 0 ? 0 : index, _order.length);
    } else {
      final int span = days.to.difference(days.from).inMinutes;
      fraction = span <= 0 ? 0.5 : at.difference(days.from).inMinutes / span;
    }
    return plot.left + _inset + fraction * (plot.width - 2 * _inset);
  }

  /// Dates written under the chart.
  List<DateTime> get marks {
    final ({DateTime from, DateTime to})? days = _days;
    if (days != null) {
      final Duration half = days.to.difference(days.from) ~/ 2;
      return <DateTime>[days.from, days.from.add(half), days.to];
    }
    return <DateTime>{
      _order.first,
      if (_order.length > 4) _order[_order.length ~/ 2],
      _order.last,
    }.toList();
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.lines,
    required this.colors,
    required this.axis,
    required this.text,
    required this.palette,
    required this.selected,
  });

  final List<ProgressMetric> lines;
  final List<Color> colors;
  final _Axis axis;
  final ProgressText text;
  final AppPalette palette;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect plot = TimeChart.plotOf(size);
    if (plot.width <= 0 || plot.height <= 0) {
      return;
    }
    final ProgressMetric main = lines.first;
    final ({double low, double high}) range = _range();
    double y(double value) {
      final double shown = text.shown(main.topic, value);
      return plot.bottom -
          (shown - range.low) / (range.high - range.low) * plot.height;
    }

    canvas.save();
    canvas.clipRRect(TimeChart.frameOf(plot));
    canvas.drawRect(plot, Paint()..color = palette.canvas);
    for (var step = 1; step < 3; step++) {
      final double at = plot.top + plot.height * step / 3;
      canvas.drawLine(
        Offset(plot.left, at),
        Offset(plot.right, at),
        Paint()..color = palette.outlineVariant.withValues(alpha: 0.5),
      );
    }
    if (main.band.isNotEmpty) {
      final List<Offset> high = <Offset>[
        for (final ProgressBandPoint point in main.band)
          Offset(axis.x(plot, point.at), y(point.target.high)),
      ];
      final List<Offset> low = <Offset>[
        for (final ProgressBandPoint point in main.band)
          Offset(axis.x(plot, point.at), y(point.target.low)),
      ];
      paintBand(canvas, high, low, palette);
      _edgeName(canvas, plot, text.l10n.progressPlanHigh, high, isAbove: true);
      _edgeName(canvas, plot, text.l10n.progressPlanLow, low, isAbove: false);
    }
    if (main.testedMax case final double tested) {
      canvas.drawLine(
        Offset(plot.left, y(tested)),
        Offset(plot.right, y(tested)),
        Paint()
          ..color = testedMaxColor(palette)
          ..strokeWidth = 1.4,
      );
    }
    for (final (int index, ProgressMetric line) in lines.indexed) {
      final List<Offset> points = <Offset>[
        for (final ProgressPoint point in line.points)
          Offset(axis.x(plot, point.at), y(point.value)),
      ];
      canvas.drawPath(
        smoothLine(points),
        Paint()
          ..color = colors[index]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      for (final Offset point in points) {
        canvas.drawCircle(point, 4.5, Paint()..color = palette.canvas);
        canvas.drawCircle(point, 3, Paint()..color = colors[index]);
      }
    }
    canvas.restore();
    _cursor(canvas, plot, y);
    _labels(canvas, plot, size, range);
  }

  /// The name of an edge of the plan, outside the area at its end.
  void _edgeName(
    Canvas canvas,
    Rect plot,
    String name,
    List<Offset> edge, {
    required bool isAbove,
  }) {
    final TextPainter label = _text(name);
    final double left = plot.right - 8 - label.width;
    // The edge may climb under the name, so its height counts from there.
    final List<double> beside = <double>[
      edge.last.dy,
      for (var index = 1; index < edge.length; index++)
        if (edge[index].dx > left)
          _heightAt(edge[index - 1], edge[index], left),
    ];
    final double top = isAbove
        ? beside.reduce(math.min) - label.height - 3
        : beside.reduce(math.max) + 3;
    label.paint(
      canvas,
      Offset(left, top.clamp(plot.top, plot.bottom - label.height)),
    );
  }

  static double _heightAt(Offset from, Offset to, double x) {
    final double share = to.dx <= from.dx
        ? 1
        : ((x - from.dx) / (to.dx - from.dx)).clamp(0, 1);
    return from.dy + (to.dy - from.dy) * share;
  }

  TextPainter _text(String value) => TextPainter(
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

  void _cursor(Canvas canvas, Rect plot, double Function(double value) y) {
    final int? selected = this.selected;
    if (selected == null) {
      return;
    }
    final double x = axis.x(plot, lines.first.points[selected].at);
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = palette.onSurface
        ..strokeWidth = 1.5,
    );
    for (final (int index, ProgressMetric line) in lines.indexed) {
      final Offset center = Offset(x, y(line.points[selected].value));
      canvas.drawCircle(center, 6, Paint()..color = palette.onSurface);
      canvas.drawCircle(center, 4, Paint()..color = colors[index]);
    }
  }

  void _labels(
    Canvas canvas,
    Rect plot,
    Size size,
    ({double low, double high}) range,
  ) {
    final double span = range.high - range.low;
    for (var step = 0; step <= 3; step++) {
      TimeChart.paintValue(
        canvas,
        plot,
        palette,
        text.axis(
          lines.first.topic,
          range.low + span * step / 3,
          isFine: span < 6,
        ),
        y: plot.bottom - plot.height * step / 3,
      );
    }
    var free = 0.0;
    for (final DateTime mark in axis.marks) {
      final TextPainter label = _text(text.date(mark));
      final double left = (axis.x(plot, mark) - label.width / 2).clamp(
        0.0,
        math.max(0, size.width - label.width),
      );
      if (left >= free) {
        label.paint(canvas, Offset(left, plot.bottom + 6));
        free = left + label.width + 8;
      }
    }
  }

  /// In the units shown, with room above and below the lines.
  ({double low, double high}) _range() {
    final ProgressMetric main = lines.first;
    final List<double> values = <double>[
      for (final ProgressMetric line in lines)
        for (final ProgressPoint point in line.points) point.value,
      for (final ProgressBandPoint point in main.band) ...<double>[
        point.target.low,
        point.target.high,
      ],
      ?main.testedMax,
    ].map((double value) => text.shown(main.topic, value)).toList();
    final double low = values.reduce(math.min);
    final double high = values.reduce(math.max);
    // Two values of the same size still leave a line in the middle.
    final double missing = math.max(
      1,
      smallestSpan(main.topic, high) - (high - low),
    );
    final double pad = math.max((high - low) * 0.12, missing / 2);
    return (
      low: low >= 0 ? math.max(0, low - pad) : low - pad,
      high: high + pad,
    );
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) {
    return oldDelegate.lines != lines ||
        oldDelegate.selected != selected ||
        oldDelegate.palette != palette ||
        oldDelegate.text.units != text.units;
  }
}

/// The plan: a pale area between its broken edges.
void paintBand(
  Canvas canvas,
  List<Offset> high,
  List<Offset> low,
  AppPalette palette, {
  double strokeWidth = 1.6,
}) {
  final Path area = Path()
    ..addPolygon(<Offset>[...high, ...low.reversed], true);
  canvas.drawPath(
    area,
    Paint()..color = palette.onSurface.withValues(alpha: 0.07),
  );
  final Paint edge = Paint()
    ..color = palette.onSurface.withValues(alpha: 0.5)
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth;
  canvas.drawPath(_broken(Path()..addPolygon(high, false)), edge);
  canvas.drawPath(_broken(Path()..addPolygon(low, false)), edge);
}

/// A line through every point without swinging past them.
Path smoothLine(List<Offset> points) {
  final Path path = Path()..moveTo(points.first.dx, points.first.dy);
  for (var index = 1; index < points.length; index++) {
    final Offset from = points[index - 1];
    final Offset to = points[index];
    final double middle = (from.dx + to.dx) / 2;
    path.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
  }
  return path;
}

Path _broken(Path source) {
  const double dash = 5;
  const double gap = 4;
  final Path broken = Path();
  for (final ui.PathMetric metric in source.computeMetrics()) {
    for (var at = 0.0; at < metric.length; at += dash + gap) {
      broken.addPath(metric.extractPath(at, at + dash), Offset.zero);
    }
  }
  return broken;
}
