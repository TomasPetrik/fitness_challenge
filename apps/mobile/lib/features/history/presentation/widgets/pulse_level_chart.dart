import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/chart_section.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Peak and the pulse after the drop, over the same clock as the heart-rate chart.
class PulseLevelChart extends StatelessWidget {
  const PulseLevelChart({
    required this.pulses,
    required this.startedAt,
    required this.endedAt,
    this.previous = const <BoutPulse>[],
    this.previousStartedAt,
    this.exerciseNames = const <String>[],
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

  static const Color currentColor = Color(0xFF5DDE7A);

  /// Work starts after the opening countdown, so minute marks stay whole.
  DateTime get _origin => workClockStart(startedAt, pulses);

  DateTime get _previousOrigin {
    final DateTime? started = previousStartedAt;
    if (started == null) {
      return _origin;
    }
    return workClockStart(started, previous);
  }

  String _nameOf(AppLocalizations l10n, int exercise) {
    return exercise < exerciseNames.length && exerciseNames[exercise].isNotEmpty
        ? exerciseNames[exercise]
        : l10n.exerciseNumber(exercise + 1);
  }

  ChartReadout _readout(AppLocalizations l10n, BoutPulse pulse) {
    final String time = _clock(
      _elapsed(pulse.startedAt, _origin),
      hours: _showsHours(_origin, endedAt),
    );
    final int? drop = pulse.drop;
    return ChartReadout(
      label: '${_nameOf(l10n, pulse.exercise)} · $time',
      value: drop == null
          ? '${pulse.peak} ${l10n.bpm}'
          : '${pulse.peak} → ${pulse.peak - drop} ${l10n.bpm} · ${_change(-drop)}',
    );
  }

  ChartFigures _figures(AppLocalizations l10n) {
    var highest = 0;
    for (final (int index, BoutPulse pulse) in pulses.indexed) {
      if (pulse.peak > pulses[highest].peak) {
        highest = index;
      }
    }
    return ChartFigures(
      initialIndex: highest,
      of: (int index) {
        final BoutPulse pulse = pulses[index];
        final int? drop = pulse.drop;
        final String time = _clock(
          _elapsed(pulse.startedAt, _origin),
          hours: _showsHours(_origin, endedAt),
        );
        return <ChartFigure>[
          ChartFigure(
            label: l10n.chartExercise,
            value: _nameOf(l10n, pulse.exercise),
            widest: <String>[
              for (final int exercise in _exerciseOrder(
                pulses,
                const <BoutPulse>[],
              ))
                _nameOf(l10n, exercise),
            ],
          ),
          ChartFigure(
            label: l10n.progressionTime,
            value: time,
            widest: <String>[time.replaceAll(RegExp('[0-9]'), '0')],
          ),
          ChartFigure(
            label: l10n.progressionPeak,
            value: '${pulse.peak} ${l10n.bpm}',
            widest: <String>['000 ${l10n.bpm}'],
          ),
          ChartFigure(
            label: l10n.progressionDrop,
            value: drop == null ? '--' : _change(-drop),
            widest: const <String>['−000'],
          ),
          if (previous.isNotEmpty)
            ChartFigure(
              label: l10n.performancePrevious,
              value: _previousOf(pulse),
              widest: const <String>['000 → 000'],
              isPrevious: true,
            ),
        ];
      },
    );
  }

  /// The same round of the same exercise in the training before this one.
  String _previousOf(BoutPulse pulse) {
    for (final BoutPulse other in previous) {
      if (other.exercise == pulse.exercise && other.round == pulse.round) {
        final int? drop = other.drop;
        return drop == null
            ? '${other.peak}'
            : '${other.peak} → ${other.peak - drop}';
      }
    }
    return '--';
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    return ChartSection(
      title: l10n.progressionPerformance,
      hint: l10n.progressionPerformanceHint,
      legend: <ChartLegendEntry>[
        for (final int exercise in _exerciseOrder(pulses, previous))
          ChartLegendEntry(
            color: exerciseCurveColor(exercise, palette.brightness),
            label: _nameOf(l10n, exercise),
          ),
        if (previous.isNotEmpty) ChartLegendEntry.previous(context),
      ],
      plot: (BuildContext context, {required bool expanded}) {
        final Widget plot = ChartScrubber(
          count: pulses.length,
          xOf: (int index, Size size) => TimeChart.x(
            TimeChart.plotOf(size),
            pulses[index].startedAt.difference(_origin),
            TimeChart.span(_origin, endedAt),
          ),
          readoutOf: (int index) => _readout(context.l10n, pulses[index]),
          figures: expanded ? _figures(context.l10n) : null,
          builder: (BuildContext context, int? selected) => CustomPaint(
            painter: _PulseLevelPainter(
              pulses: pulses,
              startedAt: _origin,
              endedAt: endedAt,
              previous: previous,
              previousStartedAt: _previousOrigin,
              palette: AppPalette.of(context),
              selected: selected == null ? null : pulses[selected],
            ),
          ),
        );
        return expanded
            ? plot
            : SizedBox(height: TimeChart.height, child: plot);
      },
    );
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
    final Rect plot = TimeChart.plotOf(size);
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

    canvas.save();
    canvas.clipRRect(TimeChart.frameOf(plot));
    canvas.drawRect(plot, Paint()..color = palette.canvas);
    if (previous.isNotEmpty) {
      _layer(canvas, plot, yOf, previous, previousStartedAt, pale: true);
    }
    _layer(canvas, plot, yOf, pulses, startedAt, pale: false);
    canvas.restore();
    final BoutPulse? cursor = selected;
    if (cursor != null) {
      _cursor(canvas, plot, yOf, cursor);
    }
    _bpmLabels(canvas, plot, range);
    TimeChart.paintTimes(
      canvas,
      plot,
      palette,
      pulseLevelAxisClocks(_duration),
      width: size.width,
    );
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
    if (pale) {
      final Color gray = previousCurveColor(palette);
      _stroke(
        canvas,
        <Offset?>[for (final mark in marks) mark.upper],
        gray,
        2.2,
      );
      _stroke(canvas, <Offset?>[for (final mark in marks) mark.lower], gray, 2);
      return;
    }
    for (var index = 0; index < marks.length - 1; index++) {
      final _Mark from = marks[index];
      final _Mark to = marks[index + 1];
      final Color color = exerciseCurveColor(
        from.exercise,
        palette.brightness,
      ).withValues(alpha: 0.9);
      final Offset? fromLower = from.lower;
      final Offset? toLower = to.lower;
      if (fromLower != null && toLower != null) {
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
      _stroke(canvas, <Offset>[from.upper, to.upper], color, 2.8);
      if (fromLower != null && toLower != null) {
        _stroke(canvas, <Offset>[fromLower, toLower], color, 2.4);
      }
    }
  }

  /// One path, so a see-through color does not add up where parts meet. A
  /// missing point leaves a gap.
  void _stroke(Canvas canvas, List<Offset?> points, Color color, double width) {
    final Path path = Path();
    for (var index = 0; index < points.length - 1; index++) {
      final Offset? from = points[index];
      final Offset? to = points[index + 1];
      if (from == null || to == null) {
        continue;
      }
      if (index == 0 || points[index - 1] == null) {
        path.moveTo(from.dx, from.dy);
      }
      _cubic(path, from, to);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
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
    final int? drop = pulse.drop;
    for (final int bpm in <int>[
      pulse.peak,
      if (drop != null) pulse.peak - drop,
    ]) {
      final Offset center = Offset(x, yOf(bpm.toDouble()));
      canvas.drawCircle(center, 6, Paint()..color = palette.onSurface);
      canvas.drawCircle(
        center,
        4,
        Paint()..color = exerciseCurveColor(pulse.exercise, palette.brightness),
      );
    }
  }

  double _x(Rect plot, DateTime at, DateTime origin) {
    return TimeChart.x(plot, at.difference(origin), _duration);
  }

  void _bpmLabels(Canvas canvas, Rect plot, ({double min, double max}) range) {
    TimeChart.paintUnit(canvas, plot, palette, 'bpm');
    for (final int step in <int>[0, 1, 2, 3]) {
      final double bpm = range.min + (range.max - range.min) * step / 3;
      TimeChart.paintValue(
        canvas,
        plot,
        palette,
        '${bpm.round()}',
        y: plot.bottom - plot.height * step / 3,
      );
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

  Duration get _duration => TimeChart.span(startedAt, endedAt);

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

/// Same five marks as the heart-rate chart: start, each quarter, and the end.
List<String> pulseLevelAxisClocks(Duration duration) {
  return <String>[
    for (final int step in const <int>[0, 1, 2, 3, 4])
      _clock(duration * (step / 4), hours: true),
  ];
}

/// A signed difference, with a real minus.
String _change(int value) {
  return switch (value) {
    < 0 => '−${-value}',
    > 0 => '+$value',
    _ => '0',
  };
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
