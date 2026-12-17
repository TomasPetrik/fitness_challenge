import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Peak and the pulse after the drop, over the same clock as the heart-rate chart.
class PulseLevelChart extends StatefulWidget {
  const PulseLevelChart({
    required this.pulses,
    required this.startedAt,
    required this.endedAt,
    this.previous = const <BoutPulse>[],
    this.previousStartedAt,
    this.exerciseNames = const <String>[],
    this.expanded = false,
    this.initialIndex,
    super.key,
  });

  final List<BoutPulse> pulses;
  final DateTime startedAt;
  final DateTime endedAt;

  /// The training of the same kind just before this one.
  final List<BoutPulse> previous;
  final DateTime? previousStartedAt;

  /// Name of each exercise, in exercise order. A gap falls back to a number.
  final List<String> exerciseNames;
  final bool expanded;
  final int? initialIndex;

  static const Color previousColor = Color(0xFFFF7A18);
  static const Color currentColor = Color(0xFF5DDE7A);

  static const double height = 210;

  @override
  State<PulseLevelChart> createState() => _PulseLevelChartState();
}

class _PulseLevelChartState extends State<PulseLevelChart> {
  int? _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  /// Work starts after the opening countdown, so minute marks stay whole.
  DateTime get _origin => workClockStart(widget.startedAt, widget.pulses);

  DateTime get _previousOrigin {
    final DateTime? started = widget.previousStartedAt;
    if (started == null) {
      return _origin;
    }
    return workClockStart(started, widget.previous);
  }

  bool get _hasPrevious => widget.previous.isNotEmpty;

  void _seek(Offset local, Size size) {
    if (widget.pulses.isEmpty) {
      return;
    }
    final Rect plot = _Plot.of(size);
    if (plot.width <= 0) {
      return;
    }
    final int span = math.max(
      1,
      widget.endedAt.difference(_origin).inMicroseconds,
    );
    var best = 0;
    var bestDistance = double.infinity;
    for (var index = 0; index < widget.pulses.length; index++) {
      final double fraction =
          widget.pulses[index].startedAt.difference(_origin).inMicroseconds /
          span;
      final double x = plot.left + fraction.clamp(0.0, 1.0) * plot.width;
      final double distance = (local.dx - x).abs();
      if (distance < bestDistance) {
        best = index;
        bestDistance = distance;
      }
    }
    setState(() => _index = best);
  }

  BoutPulse? get _selected {
    final int? index = _index;
    if (index == null || widget.pulses.isEmpty) {
      return null;
    }
    return widget.pulses[index.clamp(0, widget.pulses.length - 1)];
  }

  void _openFullScreen() {
    final int? index = _index;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (BuildContext context) {
            return _FullScreenPulseLevel(
              pulses: widget.pulses,
              startedAt: widget.startedAt,
              endedAt: widget.endedAt,
              previous: widget.previous,
              previousStartedAt: widget.previousStartedAt,
              exerciseNames: widget.exerciseNames,
              initialIndex: index,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final BoutPulse? selected = _selected;
    final Widget plot = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight);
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
            painter: _PulseLevelPainter(
              pulses: widget.pulses,
              startedAt: _origin,
              endedAt: widget.endedAt,
              previous: widget.previous,
              previousStartedAt: _previousOrigin,
              palette: palette,
              selected: selected,
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
    final Widget body = Column(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      children: <Widget>[
        _Readout(
          pulse: selected,
          startedAt: _origin,
          showHours: _showsHours(_origin, widget.endedAt),
          expanded: widget.expanded,
          onFullScreen: _openFullScreen,
        ),
        _ComparisonLegend(
          showPrevious: _hasPrevious,
          currentColors: <Color>[
            for (final int exercise in _exerciseOrder(
              widget.pulses,
              widget.previous,
            ))
              exerciseCurveColor(exercise, palette.brightness),
          ],
        ),
        if (widget.expanded)
          Expanded(child: plot)
        else
          SizedBox(
            height: PulseLevelChart.height,
            width: double.infinity,
            child: plot,
          ),
        _ExerciseLegend(
          pulses: widget.pulses,
          previous: widget.previous,
          names: widget.exerciseNames,
        ),
      ],
    );
    return body;
  }
}

class _Readout extends StatelessWidget {
  const _Readout({
    required this.pulse,
    required this.startedAt,
    required this.showHours,
    required this.expanded,
    required this.onFullScreen,
  });

  final BoutPulse? pulse;
  final DateTime startedAt;
  final bool showHours;
  final bool expanded;
  final VoidCallback onFullScreen;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final BoutPulse? shown = pulse;
    final String label = shown == null
        ? ''
        : '${_clock(_elapsed(shown.startedAt, startedAt), hours: showHours)} · ${l10n.progressionPeak} ${_bpmSlot(shown.peak)} · ${l10n.progressionDrop} ${_dropSlot(shown.drop)}';
    return SizedBox(
      height: 40,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: shown == null
                  ? const SizedBox(height: 24)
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
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

class _FullScreenPulseLevel extends StatefulWidget {
  const _FullScreenPulseLevel({
    required this.pulses,
    required this.startedAt,
    required this.endedAt,
    required this.previous,
    required this.previousStartedAt,
    required this.exerciseNames,
    required this.initialIndex,
  });

  final List<BoutPulse> pulses;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<BoutPulse> previous;
  final DateTime? previousStartedAt;
  final List<String> exerciseNames;
  final int? initialIndex;

  @override
  State<_FullScreenPulseLevel> createState() => _FullScreenPulseLevelState();
}

class _FullScreenPulseLevelState extends State<_FullScreenPulseLevel> {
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

  void _leave() {
    unawaited(AppOrientation.leaveChart());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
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
                child: PulseLevelChart(
                  pulses: widget.pulses,
                  startedAt: widget.startedAt,
                  endedAt: widget.endedAt,
                  previous: widget.previous,
                  previousStartedAt: widget.previousStartedAt,
                  exerciseNames: widget.exerciseNames,
                  expanded: true,
                  initialIndex: widget.initialIndex,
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
  static const double right = 16;
  static const double top = 22;
  static const double bottom = 28;
  static const double radius = 8;

  static Rect of(Size size) {
    return Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
  }
}

class _PulseLevelPainter extends CustomPainter {
  const _PulseLevelPainter({
    required this.pulses,
    required this.startedAt,
    required this.endedAt,
    required this.previous,
    required this.previousStartedAt,
    required this.palette,
    required this.selected,
  });

  final List<BoutPulse> pulses;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<BoutPulse> previous;
  final DateTime previousStartedAt;
  final AppPalette palette;
  final BoutPulse? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect plot = _Plot.of(size);
    if (plot.width <= 0 || plot.height <= 0) {
      return;
    }
    final ({double min, double max}) range = _range();
    double yOf(double bpm) {
      final double span = range.max - range.min;
      final double fraction = span <= 0
          ? 0.5
          : ((bpm - range.min) / span).clamp(0.0, 1.0);
      return plot.bottom - (fraction * plot.height);
    }

    final RRect rounded = RRect.fromRectAndRadius(
      plot,
      const Radius.circular(_Plot.radius),
    );
    canvas.save();
    canvas.clipRRect(rounded);
    canvas.drawRect(plot, Paint()..color = palette.canvas);
    if (previous.isNotEmpty) {
      _layer(canvas, plot, yOf, previous, previousStartedAt, pale: true);
    }
    _layer(canvas, plot, yOf, pulses, startedAt, pale: false);
    final BoutPulse? cursor = selected;
    if (cursor != null) {
      _cursor(canvas, plot, yOf, cursor);
    }
    canvas.restore();
    _bpmLabels(canvas, plot, yOf, range);
    _timeLabels(canvas, plot);
  }

  void _layer(
    Canvas canvas,
    Rect plot,
    double Function(double) yOf,
    List<BoutPulse> series,
    DateTime origin, {
    required bool pale,
  }) {
    final List<_Mark> marks = <_Mark>[
      for (final BoutPulse pulse in series)
        _Mark(
          exercise: pulse.exercise,
          upper: Offset(
            _x(plot, pulse.startedAt, origin),
            yOf(pulse.peak.toDouble()),
          ),
          lower: pulse.drop == null
              ? null
              : Offset(
                  _x(plot, pulse.startedAt, origin),
                  yOf((pulse.peak - pulse.drop!).toDouble()),
                ),
        ),
    ];
    final Color gray = palette.onSurface.withValues(alpha: 0.25);
    for (var index = 0; index < marks.length - 1; index++) {
      final _Mark from = marks[index];
      final _Mark to = marks[index + 1];
      final Color color = pale
          ? gray
          : exerciseCurveColor(
              from.exercise,
              palette.brightness,
            ).withValues(alpha: 0.9);
      final Offset? fromLower = from.lower;
      final Offset? toLower = to.lower;
      if (!pale && fromLower != null && toLower != null) {
        canvas.drawPath(
          _segmentBand(from.upper, to.upper, toLower, fromLower),
          Paint()
            ..color = exerciseCurveColor(
              from.exercise,
              palette.brightness,
            ).withValues(alpha: 0.18)
            ..style = PaintingStyle.fill,
        );
      }
      _stroke(canvas, <Offset>[from.upper, to.upper], color, pale ? 2.2 : 2.8);
      if (fromLower != null && toLower != null) {
        _stroke(canvas, <Offset>[fromLower, toLower], color, pale ? 2 : 2.4);
      }
    }
  }

  void _stroke(Canvas canvas, List<Offset> points, Color color, double width) {
    for (var index = 0; index < points.length - 1; index++) {
      final Offset from = points[index];
      final Offset to = points[index + 1];
      final double controlX = (from.dx + to.dx) / 2;
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(controlX, from.dy, controlX, to.dy, to.dx, to.dy),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _cursor(
    Canvas canvas,
    Rect plot,
    double Function(double) yOf,
    BoutPulse pulse,
  ) {
    final double x = _x(plot, pulse.startedAt, startedAt);
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = palette.onSurface
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(
      Offset(x, yOf(pulse.peak.toDouble())),
      4,
      Paint()
        ..color = exerciseCurveColor(
          pulse.exercise,
          palette.brightness,
        ).withValues(alpha: 0.95),
    );
  }

  double _x(Rect plot, DateTime at, DateTime origin) {
    final int span = math.max(1, _duration.inMicroseconds);
    final double fraction = at.difference(origin).inMicroseconds / span;
    return plot.left + fraction.clamp(0.0, 1.0) * plot.width;
  }

  void _bpmLabels(
    Canvas canvas,
    Rect plot,
    double Function(double) yOf,
    ({double min, double max}) range,
  ) {
    _text(canvas, 'bpm', const Offset(0, 2));
    for (final int step in <int>[0, 1, 2, 3]) {
      final double bpm = range.min + ((range.max - range.min) * step / 3);
      _text(canvas, '${bpm.round()}', Offset(0, yOf(bpm) - 7));
    }
  }

  void _timeLabels(Canvas canvas, Rect plot) {
    final bool hours = _duration >= const Duration(hours: 1);
    final int step = _minuteStep(_duration);
    for (var minute = 0; minute * 60 <= _duration.inSeconds; minute += step) {
      final Duration mark = Duration(minutes: minute);
      final String label = _clock(mark, hours: hours);
      final TextPainter painter = _painter(label);
      final double fraction = _duration.inMicroseconds == 0
          ? 0
          : mark.inMicroseconds / _duration.inMicroseconds;
      final double x =
          plot.left +
          (plot.width * fraction.clamp(0.0, 1.0)) -
          (painter.width / 2);
      painter.paint(canvas, Offset(x, plot.bottom + 6));
    }
  }

  ({double min, double max}) _range() {
    var low = pulses.first.peak.toDouble();
    var high = low;
    for (final BoutPulse pulse in <BoutPulse>[...previous, ...pulses]) {
      low = math.min(low, pulse.peak.toDouble());
      high = math.max(high, pulse.peak.toDouble());
      final int? drop = pulse.drop;
      if (drop == null) {
        continue;
      }
      final double recovered = (pulse.peak - drop).toDouble();
      low = math.min(low, recovered);
      high = math.max(high, recovered);
    }
    if (high <= low) {
      high = low + 10;
    }
    final double pad = (high - low) * 0.12;
    return (min: low - pad, max: high + pad);
  }

  Duration get _duration {
    final Duration span = endedAt.difference(startedAt);
    return span <= Duration.zero ? const Duration(seconds: 1) : span;
  }

  void _text(Canvas canvas, String value, Offset offset) {
    _painter(value).paint(canvas, offset);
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
  bool shouldRepaint(covariant _PulseLevelPainter oldDelegate) {
    return oldDelegate.selected?.startedAt != selected?.startedAt ||
        oldDelegate.pulses.length != pulses.length ||
        oldDelegate.palette.brightness != palette.brightness;
  }
}

Duration _elapsed(DateTime timestamp, DateTime startedAt) {
  final Duration span = timestamp.difference(startedAt);
  return span.isNegative ? Duration.zero : span;
}

/// The opening countdown is 3–10 seconds. Work, and the clock, start after it.
DateTime workClockStart(DateTime startedAt, List<BoutPulse> pulses) {
  if (pulses.isEmpty) {
    return startedAt;
  }
  var first = pulses.first.startedAt;
  for (final BoutPulse pulse in pulses.skip(1)) {
    if (pulse.startedAt.isBefore(first)) {
      first = pulse.startedAt;
    }
  }
  final Duration gap = first.difference(startedAt);
  if (gap >= const Duration(seconds: 3) && gap <= const Duration(seconds: 10)) {
    return first;
  }
  return startedAt;
}

bool _showsHours(DateTime origin, DateTime endedAt) {
  return endedAt.difference(origin) >= const Duration(hours: 1);
}

int _minuteStep(Duration duration) {
  final int minutes = duration.inMinutes;
  if (minutes <= 8) {
    return 1;
  }
  if (minutes <= 20) {
    return 2;
  }
  if (minutes <= 40) {
    return 5;
  }
  return 10;
}

/// Three digit places, so 99 and 175 keep the same width.
String _bpmSlot(int bpm) {
  final String text = '$bpm';
  if (text.length >= 3) {
    return text;
  }
  return '${'\u2007' * (3 - text.length)}$text';
}

/// A sign place plus three digits, so 9, 25, and −12 stay put.
String _dropSlot(int? drop) {
  if (drop == null) {
    return '\u2007---';
  }
  final String sign = drop < 0 ? '−' : '\u2007';
  return '$sign${_bpmSlot(drop.abs())}';
}

String _clock(Duration duration, {required bool hours}) {
  final String seconds = duration.inSeconds
      .remainder(60)
      .toString()
      .padLeft(2, '0');
  if (!hours) {
    final String minutes = duration.inMinutes.toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
  final String minutes = duration.inMinutes
      .remainder(60)
      .toString()
      .padLeft(2, '0');
  return '${duration.inHours}:$minutes:$seconds';
}

/// One hue per exercise. The same exercise keeps it on every training.
Color exerciseCurveColor(int exercise, Brightness brightness) {
  const List<double> hues = <double>[168, 275, 125, 325, 200, 82];
  final int slot = exercise < 0 ? 0 : exercise;
  final double lightness = brightness == Brightness.dark ? 0.64 : 0.4;
  return HSLColor.fromAHSL(
    1,
    hues[slot % hues.length],
    0.7,
    lightness,
  ).toColor();
}

class _Mark {
  const _Mark({
    required this.exercise,
    required this.upper,
    required this.lower,
  });

  final int exercise;
  final Offset upper;
  final Offset? lower;
}

List<int> _exerciseOrder(List<BoutPulse> pulses, List<BoutPulse> previous) {
  final List<int> order = <int>[];
  for (final BoutPulse pulse in <BoutPulse>[...pulses, ...previous]) {
    if (!order.contains(pulse.exercise)) {
      order.add(pulse.exercise);
    }
  }
  return order;
}

class _ExerciseLegend extends StatelessWidget {
  const _ExerciseLegend({
    required this.pulses,
    required this.previous,
    required this.names,
  });

  final List<BoutPulse> pulses;
  final List<BoutPulse> previous;
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final List<int> order = _exerciseOrder(pulses, previous);
    if (order.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        children: <Widget>[
          for (final int exercise in order)
            _Swatch(
              color: exerciseCurveColor(exercise, palette.brightness),
              label: exercise < names.length && names[exercise].isNotEmpty
                  ? names[exercise]
                  : l10n.exerciseNumber(exercise + 1),
              textColor: palette.onSurface,
            ),
        ],
      ),
    );
  }
}

class _ComparisonLegend extends StatelessWidget {
  const _ComparisonLegend({
    required this.showPrevious,
    required this.currentColors,
  });

  final bool showPrevious;
  final List<Color> currentColors;

  @override
  Widget build(BuildContext context) {
    if (!showPrevious) {
      return const SizedBox.shrink();
    }
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          children: <Widget>[
            if (showPrevious)
              _Swatch(
                color: palette.onSurface.withValues(alpha: 0.4),
                label: l10n.performancePrevious,
                textColor: palette.onSurface,
              ),
            _Swatch(
              color: palette.onSurface,
              spectrum: currentColors,
              label: l10n.performanceCurrent,
              textColor: palette.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.textColor,
    this.spectrum,
  });

  final Color color;
  final List<Color>? spectrum;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final List<Color>? colors = spectrum;
    final List<Color> sweep = colors == null || colors.isEmpty
        ? const <Color>[]
        : colors.length == 1
        ? <Color>[colors.first, colors.first]
        : <Color>[...colors, colors.first];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: sweep.isEmpty ? color.withValues(alpha: 0.85) : null,
            gradient: sweep.isEmpty ? null : SweepGradient(colors: sweep),
            shape: BoxShape.circle,
          ),
          child: const SizedBox.square(dimension: 8),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 13,
            height: 18 / 13,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

Path _segmentBand(
  Offset fromUpper,
  Offset toUpper,
  Offset toLower,
  Offset fromLower,
) {
  final Path path = Path()..moveTo(fromUpper.dx, fromUpper.dy);
  _cubic(path, fromUpper, toUpper);
  path.lineTo(toLower.dx, toLower.dy);
  _cubic(path, toLower, fromLower);
  path.close();
  return path;
}

void _cubic(Path path, Offset from, Offset to) {
  final double controlX = (from.dx + to.dx) / 2;
  path.cubicTo(controlX, from.dy, controlX, to.dy, to.dx, to.dy);
}
