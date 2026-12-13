import 'dart:ui' as ui;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// One dot on a progression line.
class ProgressionDot {
  const ProgressionDot({
    required this.at,
    required this.value,
    required this.valueLabel,
    required this.dateLabel,
    this.color,
  });

  final DateTime at;
  final double value;
  final String valueLabel;
  final String dateLabel;

  /// Zone color of this point. The stroke keeps it until the next point.
  final Color? color;
}

/// One exercise or measure drawn across repeated sessions.
class ProgressionLine {
  const ProgressionLine({
    required this.color,
    required this.dots,
    this.strokeWidth = 2.5,
    this.dashed = false,
  });

  final Color color;
  final List<ProgressionDot> dots;
  final double strokeWidth;

  /// The After 1 min curve is broken so it stays distinct from the peak.
  final bool dashed;
}

/// Time on the horizontal axis, one line per exercise or measure.
class ProgressionChart extends StatefulWidget {
  const ProgressionChart({
    required this.lines,
    required this.dateColor,
    this.expand = false,
    this.band = false,
    this.bpmAxis = false,
    this.bpmColor,
    super.key,
  });

  final List<ProgressionLine> lines;
  final Color dateColor;

  /// Fills the parent. The full-screen page uses this.
  final bool expand;

  /// Smooth curves with a fill between the first two lines, like the performance graph.
  final bool band;

  /// Left-hand bpm scale instead of a number on every dot.
  final bool bpmAxis;

  /// Smooth color along the curve, sampled from the bpm at each height.
  final Color Function(double bpm)? bpmColor;

  static const double height = 196;

  @override
  State<ProgressionChart> createState() => _ProgressionChartState();
}

class _ProgressionChartState extends State<ProgressionChart> {
  ui.Picture? _picture;
  Size _pictureSize = Size.zero;

  @override
  void dispose() {
    _picture?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ProgressionChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_chartContentEquals(oldWidget, widget)) {
      _picture?.dispose();
      _picture = null;
      _pictureSize = Size.zero;
    }
  }

  void _ensurePicture(Size size, bool showValues) {
    if (size.width <= 0 || size.height <= 0) {
      return;
    }
    if (_picture != null && _pictureSize == size) {
      return;
    }
    final _ProgressPainter painter = _ProgressPainter(
      lines: widget.lines,
      dateColor: widget.dateColor,
      showValues: showValues,
      band: widget.band,
      bpmAxis: widget.bpmAxis,
      bpmColor: widget.bpmColor,
    );
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), size);
    _picture?.dispose();
    _picture = recorder.endRecording();
    _pictureSize = size;
  }

  @override
  Widget build(BuildContext context) {
    final bool showValues =
        !widget.bpmAxis &&
        widget.lines.every((ProgressionLine line) => line.dots.length <= 6);
    final Widget paint = RepaintBoundary(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          final double height =
              widget.expand ? constraints.maxHeight : ProgressionChart.height;
          final Size size = Size(width, height);
          _ensurePicture(size, showValues);
          return CustomPaint(
            isComplex: _picture != null,
            painter: _picture == null
                ? null
                : _PictureBlitPainter(_picture!),
            size: size,
          );
        },
      ),
    );
    if (widget.expand) {
      return paint;
    }
    return SizedBox(
      height: ProgressionChart.height,
      width: double.infinity,
      child: paint,
    );
  }
}

/// Draws a chart recorded into a [ui.Picture]. Raster work runs once per cache entry.
class _PictureBlitPainter extends CustomPainter {
  const _PictureBlitPainter(this.picture);

  final ui.Picture picture;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPicture(picture);
  }

  @override
  bool shouldRepaint(covariant _PictureBlitPainter oldDelegate) {
    return !identical(picture, oldDelegate.picture);
  }
}

bool _chartContentEquals(ProgressionChart a, ProgressionChart b) {
  if (a.dateColor != b.dateColor ||
      a.band != b.band ||
      a.bpmAxis != b.bpmAxis ||
      a.bpmColor != b.bpmColor ||
      a.lines.length != b.lines.length) {
    return false;
  }
  for (var index = 0; index < a.lines.length; index++) {
    final ProgressionLine left = a.lines[index];
    final ProgressionLine right = b.lines[index];
    if (left.color != right.color ||
        left.dashed != right.dashed ||
        left.strokeWidth != right.strokeWidth ||
        left.dots.length != right.dots.length) {
      return false;
    }
    for (var dot = 0; dot < left.dots.length; dot++) {
      final ProgressionDot ld = left.dots[dot];
      final ProgressionDot rd = right.dots[dot];
      if (ld.at != rd.at ||
          ld.value != rd.value ||
          ld.valueLabel != rd.valueLabel ||
          ld.dateLabel != rd.dateLabel ||
          ld.color != rd.color) {
        return false;
      }
    }
  }
  return true;
}

class _ProgressPainter extends CustomPainter {
  const _ProgressPainter({
    required this.lines,
    required this.dateColor,
    required this.showValues,
    required this.band,
    required this.bpmAxis,
    required this.bpmColor,
  });

  final List<ProgressionLine> lines;
  final Color dateColor;
  final bool showValues;
  final bool band;
  final bool bpmAxis;
  final Color Function(double bpm)? bpmColor;

  static const double _top = 18;
  static const double _bottom = 22;
  static const double _side = 16;
  static const double _bpmGutter = 34;
  static const double _ringRadius = 2.2;
  static const double _ringStroke = 1.1;

  @override
  void paint(Canvas canvas, Size size) {
    if (lines.isEmpty || size.width <= 0 || size.height <= 0) {
      return;
    }
    final double left = bpmAxis ? _bpmGutter : _side;
    final double plotHeight = size.height - _top - _bottom;
    final double plotWidth = size.width - left - _side;
    if (plotHeight <= 0 || plotWidth <= 0) {
      return;
    }
    final List<DateTime> sessions = <DateTime>[];
    double? low;
    double? high;
    for (final ProgressionLine line in lines) {
      for (final ProgressionDot dot in line.dots) {
        sessions.add(dot.at);
        low = low == null || dot.value < low ? dot.value : low;
        high = high == null || dot.value > high ? dot.value : high;
      }
    }
    if (sessions.isEmpty || low == null || high == null) {
      return;
    }
    final double floorValue;
    final double ceiling;
    if (bpmAxis) {
      if (high <= low) {
        high = low + 10;
      }
      final double pad = (high - low) * 0.12;
      floorValue = low - pad;
      ceiling = high + pad;
    } else {
      floorValue = 0;
      ceiling = high <= 0 ? 1 : high * 1.18;
    }
    sessions.sort();
    final List<DateTime> places = <DateTime>[];
    for (final DateTime at in sessions) {
      if (places.isEmpty || places.last != at) {
        places.add(at);
      }
    }
    final Map<DateTime, int> placeOf = <DateTime, int>{
      for (var index = 0; index < places.length; index++) places[index]: index,
    };
    final double span = ceiling - floorValue;
    Offset at(DateTime when, double value) {
      final double t = progressionFraction(placeOf[when] ?? 0, places.length);
      final double fraction = span <= 0 ? 0.5 : (value - floorValue) / span;
      final double y = _top + (1 - fraction.clamp(0.0, 1.0)) * plotHeight;
      return Offset(left + t * plotWidth, y);
    }

    final double floor = _top + plotHeight;
    if (bpmAxis) {
      _bpmAxis(canvas, floorValue, ceiling, plotHeight);
    }
    canvas.drawLine(
      Offset(left, floor),
      Offset(size.width - _side, floor),
      Paint()
        ..color = dateColor.withValues(alpha: 0.45)
        ..strokeWidth = 1,
    );

    final Rect plot = Rect.fromLTWH(left, _top, plotWidth, plotHeight);
    final Shader? gradient = _bpmShader(plot, floorValue, ceiling);
    final List<Offset> rings = <Offset>[
      for (final ProgressionLine line in lines)
        for (final ProgressionDot dot in line.dots) at(dot.at, dot.value),
    ];
    canvas.save();
    canvas.clipPath(_aroundRings(size, rings));
    if (band && lines.length >= 2) {
      _band(canvas, lines[0], lines.last, at, gradient);
    }
    for (final ProgressionLine line in lines) {
      if (line.dots.length < 2) {
        continue;
      }
      final Paint stroke = Paint()
        ..color = gradient == null ? line.color : const Color(0xFFFFFFFF)
        ..shader = gradient
        ..style = PaintingStyle.stroke
        ..strokeWidth = line.strokeWidth
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.butt;
      final Offset start = at(line.dots.first.at, line.dots.first.value);
      final Path path = Path()..moveTo(start.dx, start.dy);
      Offset previous = start;
      for (var index = 1; index < line.dots.length; index++) {
        final Offset point = at(line.dots[index].at, line.dots[index].value);
        final double controlX = (previous.dx + point.dx) / 2;
        path.cubicTo(
          controlX,
          previous.dy,
          controlX,
          point.dy,
          point.dx,
          point.dy,
        );
        previous = point;
      }
      canvas.drawPath(line.dashed ? _dashed(path) : path, stroke);
    }
    canvas.restore();

    final Set<int> dated = <int>{};
    for (final ProgressionLine line in lines) {
      for (final ProgressionDot dot in line.dots) {
        final Offset point = at(dot.at, dot.value);
        canvas.drawCircle(
          point,
          _ringRadius,
          Paint()
            ..color = bpmColor?.call(dot.value) ?? dot.color ?? line.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = _ringStroke,
        );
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

  Path _aroundRings(Size size, List<Offset> rings) {
    final Path clip = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(-4, -4, size.width + 8, size.height + 8));
    const double hole = _ringRadius + _ringStroke / 2;
    for (final Offset center in rings) {
      clip.addOval(Rect.fromCircle(center: center, radius: hole));
    }
    return clip;
  }

  Path _dashed(Path source) {
    const List<double> pattern = <double>[7, 5];
    final Path dashed = Path();
    for (final ui.PathMetric metric in source.computeMetrics()) {
      var distance = 0.0;
      var draw = true;
      var index = 0;
      while (distance < metric.length) {
        final double span = pattern[index % pattern.length];
        final double next = distance + span > metric.length
            ? metric.length
            : distance + span;
        if (draw) {
          dashed.addPath(metric.extractPath(distance, next), Offset.zero);
        }
        distance = next;
        draw = !draw;
        index++;
      }
    }
    return dashed;
  }

  Shader? _bpmShader(Rect plot, double low, double high) {
    final Color Function(double bpm)? colorFor = bpmColor;
    if (colorFor == null || plot.height <= 0) {
      return null;
    }
    const int steps = 48;
    final List<Color> colors = <Color>[];
    final List<double> stops = <double>[];
    for (var step = 0; step <= steps; step++) {
      final double t = step / steps;
      colors.add(colorFor(high - (high - low) * t));
      stops.add(t);
    }
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
      stops: stops,
    ).createShader(plot);
  }

  void _bpmAxis(Canvas canvas, double low, double high, double plotHeight) {
    _text(
      canvas,
      'bpm',
      const Offset(0, 2),
      dateColor,
      _bpmGutter,
      centered: false,
      above: true,
    );
    for (final int step in <int>[0, 1, 2, 3]) {
      final double bpm = low + ((high - low) * step / 3);
      final double y = _top + (1 - step / 3) * plotHeight;
      _text(
        canvas,
        '${bpm.round()}',
        Offset(0, y - 7),
        dateColor,
        _bpmGutter,
        centered: false,
        above: true,
      );
    }
  }

  void _band(
    Canvas canvas,
    ProgressionLine upper,
    ProgressionLine lower,
    Offset Function(DateTime when, double value) at,
    Shader? gradient,
  ) {
    final Map<int, Offset> below = <int, Offset>{
      for (final ProgressionDot dot in lower.dots)
        dot.at.millisecondsSinceEpoch: at(dot.at, dot.value),
    };
    final List<Offset> top = <Offset>[];
    final List<Offset> bottom = <Offset>[];
    for (final ProgressionDot dot in upper.dots) {
      final Offset? floor = below[dot.at.millisecondsSinceEpoch];
      if (floor == null) {
        continue;
      }
      top.add(at(dot.at, dot.value));
      bottom.add(floor);
    }
    if (top.length < 2) {
      return;
    }
    final Path path = Path()..moveTo(top.first.dx, top.first.dy);
    for (var index = 1; index < top.length; index++) {
      final double controlX = (top[index - 1].dx + top[index].dx) / 2;
      path.cubicTo(
        controlX,
        top[index - 1].dy,
        controlX,
        top[index].dy,
        top[index].dx,
        top[index].dy,
      );
    }
    path.lineTo(bottom.last.dx, bottom.last.dy);
    for (var index = bottom.length - 1; index > 0; index--) {
      final double controlX = (bottom[index].dx + bottom[index - 1].dx) / 2;
      path.cubicTo(
        controlX,
        bottom[index].dy,
        controlX,
        bottom[index - 1].dy,
        bottom[index - 1].dx,
        bottom[index - 1].dy,
      );
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = gradient == null
            ? upper.color.withValues(alpha: 0.18)
            : const Color(0x38FFFFFF)
        ..shader = gradient
        ..style = PaintingStyle.fill,
    );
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
        oldDelegate.band != band ||
        oldDelegate.bpmAxis != bpmAxis ||
        oldDelegate.lines.length != lines.length) {
      return true;
    }
    for (var index = 0; index < lines.length; index++) {
      final ProgressionLine previous = oldDelegate.lines[index];
      final ProgressionLine next = lines[index];
      if (previous.color != next.color ||
          previous.dashed != next.dashed ||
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

/// Horizontal place of session [index] among [count] sessions.
///
/// The first session sits on the left edge. Up to eight sessions then step
/// by 12.5% of the width. More than eight share the width in equal steps
/// and the last session sits on the right edge.
double progressionFraction(int index, int count) {
  if (count <= 1) {
    return 0;
  }
  if (count <= 8) {
    return index / 8;
  }
  return index / (count - 1);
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
