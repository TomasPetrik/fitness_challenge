import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/chart_section.dart';
import 'package:fitness_challenge/features/history/domain/emom_reps.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/pulse_level_chart.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One exercise on a volume chart.
class EmomOutputBar {
  const EmomOutputBar({
    required this.label,
    required this.value,
    required this.slot,
  });

  final String label;

  /// Volume of this exercise. EMOM adds the repetitions of each minute.
  /// An older session multiplies one count by the minutes.
  /// Strength is kilograms times the repetitions across its sets.
  final double value;

  /// Exercise index, so a previous session lines up on the same lift.
  final int slot;
}

/// Output of every EMOM exercise.
///
/// Per-minute repetitions add up. An older session multiplies one count by
/// that exercise's minutes. [plan] fills counts and names for a session
/// saved before they were stored.
List<EmomOutputBar> emomOutputBars(
  SavedTraining training,
  AppLocalizations l10n, {
  EmomPlan? plan,
}) {
  if (training.kind != TrainingKind.emom) {
    return const <EmomOutputBar>[];
  }
  if (emomHasMinuteReps(training)) {
    return _minuteBars(training, l10n, plan);
  }
  if (!training.hasExerciseReps) {
    return const <EmomOutputBar>[];
  }
  final fromPlan =
      plan != null && plan.slots.length == training.exerciseReps.length;
  final counts = training.hasEmomCounts
      ? training.emomCounts
      : fromPlan
      ? plan.counts
      : const <int>[];
  if (counts.isEmpty) {
    return const <EmomOutputBar>[];
  }
  final length = training.exerciseReps.length > counts.length
      ? counts.length
      : training.exerciseReps.length;
  return <EmomOutputBar>[
    for (var index = 0; index < length; index++)
      if (counts[index] > 0)
        EmomOutputBar(
          label: trainingExerciseTitle(l10n, training, index, emomPlan: plan),
          value: ((training.exerciseReps[index] ?? 0) * counts[index])
              .toDouble(),
          slot: index,
        ),
  ];
}

List<EmomOutputBar> _minuteBars(
  SavedTraining training,
  AppLocalizations l10n,
  EmomPlan? plan,
) {
  return <EmomOutputBar>[
    for (var index = 0; index < training.exerciseSetReps.length; index++)
      if (emomExerciseVolume(training, index) case final int volume)
        EmomOutputBar(
          label: trainingExerciseTitle(l10n, training, index, emomPlan: plan),
          value: volume.toDouble(),
          slot: index,
        ),
  ];
}

/// Strength volume of each lift: weight times the repetitions in its sets.
///
/// [plan] names the lifts when the session was saved before names were stored.
List<EmomOutputBar> strengthVolumeBars(
  SavedTraining training,
  AppLocalizations l10n, {
  StrengthPlan? plan,
}) {
  if (training.kind != TrainingKind.strength ||
      (!training.hasExerciseWeights && !training.hasExerciseSetReps)) {
    return const <EmomOutputBar>[];
  }
  final int count = _liftCount(training);
  final StrengthPlan lifts = plan ?? StrengthPlan.standard();
  return <EmomOutputBar>[
    for (var index = 0; index < count; index++)
      if (_liftVolume(training, index) case final double volume)
        EmomOutputBar(
          label: trainingExerciseTitle(
            l10n,
            training,
            index,
            strengthPlan: lifts,
          ),
          value: volume,
          slot: index,
        ),
  ];
}

int _liftCount(SavedTraining training) {
  var count = training.exerciseWeights.length;
  if (training.exerciseSetReps.length > count) {
    count = training.exerciseSetReps.length;
  }
  if (training.exerciseMoves.length > count) {
    count = training.exerciseMoves.length;
  }
  return count;
}

double? _liftVolume(SavedTraining training, int index) {
  return strengthLiftVolume(
    index < training.exerciseWeights.length
        ? training.exerciseWeights[index]
        : '',
    index < training.exerciseSetReps.length
        ? training.exerciseSetReps[index]
        : const <int?>[],
  );
}

/// Name of one logged exercise. A missing name falls back to the saved plan.
String trainingExerciseTitle(
  AppLocalizations l10n,
  SavedTraining training,
  int index, {
  EmomPlan? emomPlan,
  StrengthPlan? strengthPlan,
}) {
  if (index < training.exerciseMoves.length) {
    final StandardMove? move = _moveNamed(training.exerciseMoves[index]);
    if (move != null) {
      return standardMoveTitle(l10n, move);
    }
  }
  if (training.kind == TrainingKind.emom &&
      emomPlan != null &&
      index < emomPlan.slots.length) {
    return standardMoveTitle(l10n, emomPlan.slots[index].move);
  }
  if (training.kind == TrainingKind.strength) {
    final List<StandardMove> lifts =
        (strengthPlan ?? StrengthPlan.standard()).moves;
    if (index < lifts.length) {
      return standardMoveTitle(l10n, lifts[index]);
    }
  }
  final StandardLevel? level = switch (training.kind) {
    TrainingKind.gold => StandardLevel.gold,
    TrainingKind.silver => StandardLevel.silver,
    TrainingKind.bronze => StandardLevel.bronze,
    _ => null,
  };
  if (level != null && index < level.moves.length) {
    return standardMoveTitle(l10n, level.moves[index]);
  }
  return l10n.exerciseNumber(index + 1);
}

StandardMove? _moveNamed(String name) {
  for (final move in StandardMove.values) {
    if (move.name == name) {
      return move;
    }
  }
  return null;
}

/// Line of EMOM volume, one point per exercise.
///
/// From the second EMOM onward the previous session lies under the current
/// one: gray, then light green. Curves only, with no fill between them.
class EmomOutputChart extends ConsumerWidget {
  const EmomOutputChart({
    required this.training,
    required this.bars,
    this.plan,
    super.key,
  });

  final SavedTraining training;
  final List<EmomOutputBar> bars;
  final EmomPlan? plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final List<SavedTraining> history =
        ref.watch(trainingHistoryProvider).asData?.value ??
        const <SavedTraining>[];
    final SavedTraining? previous = _previousOfKind(
      history,
      training,
      TrainingKind.emom,
    );
    final List<EmomOutputBar> previousBars = previous == null
        ? const <EmomOutputBar>[]
        : emomOutputBars(previous, l10n, plan: plan);
    return _VolumeCurves(
      hint: l10n.detailOutputHint,
      bars: bars,
      previous: _aligned(bars, previousBars),
    );
  }
}

/// Strength volume, one point per lift, compared with the previous session.
class StrengthVolumeChart extends ConsumerWidget {
  const StrengthVolumeChart({
    required this.training,
    required this.bars,
    this.plan,
    super.key,
  });

  final SavedTraining training;
  final List<EmomOutputBar> bars;
  final StrengthPlan? plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final List<SavedTraining> history =
        ref.watch(trainingHistoryProvider).asData?.value ??
        const <SavedTraining>[];
    final SavedTraining? previous = _previousOfKind(
      history,
      training,
      TrainingKind.strength,
    );
    final List<EmomOutputBar> previousBars = previous == null
        ? const <EmomOutputBar>[]
        : strengthVolumeBars(previous, l10n, plan: plan);
    return _VolumeCurves(
      hint: l10n.detailStrengthVolumeHint,
      unit: l10n.weightUnit,
      bars: bars,
      previous: _aligned(bars, previousBars),
    );
  }
}

class _VolumeCurves extends StatelessWidget {
  const _VolumeCurves({
    required this.hint,
    required this.bars,
    required this.previous,
    this.unit,
  });

  final String hint;
  final List<EmomOutputBar> bars;
  final List<double?> previous;

  /// Unit of the volume. Repetitions have none.
  final String? unit;

  static const double _height = 172;

  String _withUnit(double value) {
    return <String>[_volumeText(value), ?unit].join(' ');
  }

  ChartReadout _readout(int index) {
    final double current = bars[index].value;
    final double? earlier = index < previous.length ? previous[index] : null;
    return ChartReadout(
      label: bars[index].label,
      value: <String>[
        _withUnit(current),
        if (earlier != null) _volumeChange(current - earlier),
      ].join(' · '),
    );
  }

  ChartFigures _figures(AppLocalizations l10n) {
    var highest = 0;
    for (final (int index, EmomOutputBar bar) in bars.indexed) {
      if (bar.value > bars[highest].value) {
        highest = index;
      }
    }
    final List<double?> earlier = <double?>[
      for (var index = 0; index < bars.length; index++)
        index < previous.length ? previous[index] : null,
    ];
    final List<String> changes = <String>[
      for (final (int index, double? value) in earlier.indexed)
        value == null ? '--' : _volumeChange(bars[index].value - value),
    ];
    final List<String> before = <String>[
      for (final double? value in earlier)
        value == null ? '--' : _withUnit(value),
    ];
    final List<String> names = <String>[
      for (final EmomOutputBar bar in bars) bar.label,
    ];
    final List<String> volumes = <String>[
      for (final EmomOutputBar bar in bars) _withUnit(bar.value),
    ];
    final bool compared = earlier.any((double? value) => value != null);
    return ChartFigures(
      initialIndex: highest,
      of: (int index) => <ChartFigure>[
        ChartFigure(
          label: l10n.chartExercise,
          value: names[index],
          widest: names,
        ),
        ChartFigure(
          label: l10n.detailOutput,
          value: volumes[index],
          widest: volumes,
        ),
        if (compared) ...<ChartFigure>[
          ChartFigure(
            label: l10n.chartDifference,
            value: changes[index],
            widest: changes,
          ),
          ChartFigure(
            label: l10n.performancePrevious,
            value: before[index],
            widest: before,
            isPrevious: true,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool showPrevious = previous.any((double? value) => value != null);
    return ChartSection(
      title: l10n.detailOutput,
      hint: hint,
      legend: <ChartLegendEntry>[
        if (showPrevious) ...<ChartLegendEntry>[
          ChartLegendEntry(
            color: PulseLevelChart.currentColor,
            label: l10n.performanceCurrent,
          ),
          ChartLegendEntry.previous(context),
        ],
      ],
      plot: (BuildContext context, {required bool expanded}) {
        final AppPalette palette = AppPalette.of(context);
        final Widget plot = ChartScrubber(
          count: bars.length,
          xOf: (int index, Size size) =>
              _VolumePlot.x(index, bars.length, size.width),
          readoutOf: _readout,
          figures: expanded ? _figures(context.l10n) : null,
          builder: (BuildContext context, int? selected) =>
              _curves(palette, selected, bubble: !expanded),
        );
        return Column(
          children: <Widget>[
            if (expanded)
              Expanded(child: plot)
            else
              SizedBox(height: _height, child: plot),
            Row(
              // The curve runs from the left in every language.
              textDirection: TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final EmomOutputBar bar in bars)
                  Expanded(
                    child: Text(
                      bar.label.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _label(palette),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// The curves, with the volume written above every point but the one the
  /// bubble already names.
  Widget _curves(AppPalette palette, int? selected, {required bool bubble}) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = constraints.biggest;
        final List<double> values = <double>[
          for (final EmomOutputBar bar in bars) bar.value,
        ];
        final double peak = _VolumePlot.peak(values, previous);
        final double column = size.width / bars.length;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              painter: _OutputLinePainter(
                values: values,
                previous: previous,
                baseline: palette.outline.withValues(alpha: 0.45),
                selected: selected,
                guideToBubble: bubble,
                previousColor: previousCurveColor(palette),
                guide: palette.onSurface,
              ),
            ),
            for (final (int index, double value) in values.indexed)
              if (!bubble || index != selected)
                Positioned(
                  left:
                      _VolumePlot.x(index, bars.length, size.width) -
                      column / 2,
                  width: column,
                  bottom:
                      size.height - _VolumePlot.y(value, peak, size.height) + 6,
                  child: Text(
                    _volumeText(value),
                    textAlign: TextAlign.center,
                    style: _value(palette.onSurface),
                  ),
                ),
          ],
        );
      },
    );
  }
}

/// Where the points of the volume chart lie.
abstract final class _VolumePlot {
  /// Room for the bubble and for the number above the highest point.
  static const double top = 40;
  static const double bottom = 10;

  static double x(int index, int count, double width) {
    return (index + 0.5) / count * width;
  }

  static double y(double value, double peak, double height) {
    final double fraction = peak <= 0 ? 0 : value / peak;
    return top + (1 - fraction) * (height - top - bottom);
  }

  static double peak(List<double> values, List<double?> previous) {
    var peak = 0.0;
    for (final double? value in <double?>[...values, ...previous]) {
      if (value != null && value > peak) {
        peak = value;
      }
    }
    return peak;
  }
}

List<double?> _aligned(
  List<EmomOutputBar> current,
  List<EmomOutputBar> previous,
) {
  final Map<int, double> bySlot = <int, double>{
    for (final EmomOutputBar bar in previous) bar.slot: bar.value,
  };
  return <double?>[for (final EmomOutputBar bar in current) bySlot[bar.slot]];
}

SavedTraining? _previousOfKind(
  List<SavedTraining> history,
  SavedTraining current,
  TrainingKind kind,
) {
  SavedTraining? best;
  for (final SavedTraining other in history) {
    if (other.id == current.id ||
        other.isDeleted ||
        other.kind != kind ||
        !other.startedAt.isBefore(current.startedAt)) {
      continue;
    }
    if (best == null || other.startedAt.isAfter(best.startedAt)) {
      best = other;
    }
  }
  return best;
}

class _OutputLinePainter extends CustomPainter {
  const _OutputLinePainter({
    required this.values,
    required this.previous,
    required this.baseline,
    required this.selected,
    required this.previousColor,
    required this.guide,
    required this.guideToBubble,
  });

  final List<double> values;
  final List<double?> previous;
  final Color baseline;
  final int? selected;
  final Color previousColor;
  final Color guide;

  /// The line of the cursor goes on above the point, up to the bubble.
  final bool guideToBubble;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 0 || size.height <= 0) {
      return;
    }
    if (size.height <= _VolumePlot.top + _VolumePlot.bottom) {
      return;
    }
    final double peak = _VolumePlot.peak(values, previous);
    final int count = values.length;
    Offset point(int index, double value) {
      return Offset(
        _VolumePlot.x(index, count, size.width),
        _VolumePlot.y(value, peak, size.height),
      );
    }

    final double floor = size.height - _VolumePlot.bottom;
    canvas.drawLine(
      Offset(0, floor),
      Offset(size.width, floor),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );
    _curve(canvas, <Offset?>[
      for (var index = 0; index < count; index++)
        index < previous.length && previous[index] != null
            ? point(index, previous[index]!)
            : null,
    ], previousColor);
    _curve(canvas, <Offset?>[
      for (var index = 0; index < count; index++) point(index, values[index]),
    ], PulseLevelChart.currentColor);
    final int? chosen = selected;
    if (chosen != null && chosen >= 0 && chosen < count) {
      final Offset current = point(chosen, values[chosen]);
      canvas.drawLine(
        Offset(current.dx, guideToBubble ? _VolumePlot.top - 16 : current.dy),
        Offset(current.dx, floor),
        Paint()
          ..color = guide
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(current, 6, Paint()..color = guide);
      canvas.drawCircle(
        current,
        4,
        Paint()..color = PulseLevelChart.currentColor,
      );
    }
  }

  void _curve(Canvas canvas, List<Offset?> points, Color color) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    // One path, so a see-through color does not add up where parts meet.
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
      final double controlX = (from.dx + to.dx) / 2;
      path.cubicTo(controlX, from.dy, controlX, to.dy, to.dx, to.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _OutputLinePainter oldDelegate) {
    if (oldDelegate.baseline != baseline ||
        oldDelegate.previousColor != previousColor ||
        oldDelegate.guide != guide ||
        oldDelegate.selected != selected ||
        oldDelegate.values.length != values.length ||
        oldDelegate.previous.length != previous.length) {
      return true;
    }
    for (var index = 0; index < values.length; index++) {
      if (oldDelegate.values[index] != values[index]) {
        return true;
      }
    }
    for (var index = 0; index < previous.length; index++) {
      if (oldDelegate.previous[index] != previous[index]) {
        return true;
      }
    }
    return false;
  }
}

String _volumeText(double value) {
  if ((value - value.roundToDouble()).abs() < 0.001) {
    return value.round().toString();
  }
  final String fixed = value.toStringAsFixed(2);
  return fixed
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

/// A signed difference, with a real minus.
String _volumeChange(double value) {
  final String size = _volumeText(value.abs());
  if (size == '0') {
    return size;
  }
  return value < 0 ? '−$size' : '+$size';
}

TextStyle _value(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: color,
  );
}

TextStyle _label(AppPalette palette) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.4,
    color: palette.onSurface,
  );
}
