import 'dart:async';

import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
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
/// one: orange, then light green. Curves only, with no fill between them.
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
    final palette = AppPalette.of(context);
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
      palette: palette,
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
    final AppPalette palette = AppPalette.of(context);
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
      palette: palette,
      hint: l10n.detailStrengthVolumeHint,
      bars: bars,
      previous: _aligned(bars, previousBars),
    );
  }
}

class _VolumeCurves extends StatefulWidget {
  const _VolumeCurves({
    required this.palette,
    required this.hint,
    required this.bars,
    required this.previous,
    this.expanded = false,
    this.initialIndex,
  });

  final AppPalette palette;
  final String hint;
  final List<EmomOutputBar> bars;
  final List<double?> previous;
  final bool expanded;
  final int? initialIndex;

  static const double _plotHeight = 148;

  @override
  State<_VolumeCurves> createState() => _VolumeCurvesState();
}

class _VolumeCurvesState extends State<_VolumeCurves> {
  int? _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void _seek(Offset local, Size size) {
    final int count = widget.bars.length;
    if (count == 0 || size.width <= 0) {
      return;
    }
    var best = 0;
    var bestDistance = double.infinity;
    for (var index = 0; index < count; index++) {
      final double x = (index + 0.5) / count * size.width;
      final double distance = (local.dx - x).abs();
      if (distance < bestDistance) {
        best = index;
        bestDistance = distance;
      }
    }
    setState(() => _index = best);
  }

  InlineSpan _volumeReadout(EmomOutputBar bar, int index, TextStyle base) {
    final String current = _volumeText(bar.value);
    final double? earlier = index < widget.previous.length
        ? widget.previous[index]
        : null;
    return TextSpan(
      style: base,
      children: <InlineSpan>[
        if (earlier == null)
          TextSpan(text: current)
        else ...<InlineSpan>[
          TextSpan(
            text: _volumeText(earlier),
            style: const TextStyle(color: PulseLevelChart.previousColor),
          ),
          const TextSpan(text: ' → '),
          TextSpan(
            text: current,
            style: const TextStyle(color: PulseLevelChart.currentColor),
          ),
        ],
        TextSpan(text: ' · ${bar.label}'),
      ],
    );
  }

  void _openFullScreen() {
    final int? index = _index;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (BuildContext context) {
            return _FullScreenVolume(
              palette: widget.palette,
              hint: widget.hint,
              bars: widget.bars,
              previous: widget.previous,
              initialIndex: index,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = widget.palette;
    final bool showPrevious = widget.previous.any(
      (double? value) => value != null,
    );
    final int? selected = _index == null || widget.bars.isEmpty
        ? null
        : _index!.clamp(0, widget.bars.length - 1);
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
            painter: _OutputLinePainter(
              values: <double>[
                for (final EmomOutputBar bar in widget.bars) bar.value,
              ],
              previous: widget.previous,
              baseline: palette.outline.withValues(alpha: 0.45),
              selected: widget.bars.isEmpty ? null : selected,
              cursor: PulseLevelChart.currentColor,
              guide: palette.onSurface,
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
    return Column(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.detailOutput.toUpperCase(), style: _headline(palette)),
        const SizedBox(height: 2),
        Text(widget.hint, style: _hint(palette)),
        const SizedBox(height: 12),
        _VolumeLegend(showPrevious: showPrevious),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: selected == null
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
                            child: Text.rich(
                              _volumeReadout(
                                widget.bars[selected],
                                selected,
                                TextStyle(
                                  fontFamily: AppFonts.body,
                                  color: palette.onSurface,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                ),
              ),
              if (!widget.expanded)
                IconButton(
                  tooltip: l10n.chartFullScreen,
                  onPressed: _openFullScreen,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 40,
                  ),
                  icon: Icon(Icons.fullscreen, color: palette.onSurface),
                ),
            ],
          ),
        ),
        Row(
          children: <Widget>[
            for (final EmomOutputBar bar in widget.bars)
              Expanded(
                child: Text(
                  _volumeText(bar.value),
                  textAlign: TextAlign.center,
                  style: _value(PulseLevelChart.currentColor),
                ),
              ),
          ],
        ),
        if (widget.expanded)
          Expanded(child: plot)
        else
          SizedBox(
            height: _VolumeCurves._plotHeight,
            width: double.infinity,
            child: plot,
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final EmomOutputBar bar in widget.bars)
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
  }
}

class _FullScreenVolume extends StatefulWidget {
  const _FullScreenVolume({
    required this.palette,
    required this.hint,
    required this.bars,
    required this.previous,
    required this.initialIndex,
  });

  final AppPalette palette;
  final String hint;
  final List<EmomOutputBar> bars;
  final List<double?> previous;
  final int? initialIndex;

  @override
  State<_FullScreenVolume> createState() => _FullScreenVolumeState();
}

class _FullScreenVolumeState extends State<_FullScreenVolume> {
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
                child: _VolumeCurves(
                  palette: widget.palette,
                  hint: widget.hint,
                  bars: widget.bars,
                  previous: widget.previous,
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
    required this.cursor,
    required this.guide,
  });

  final List<double> values;
  final List<double?> previous;
  final Color baseline;
  final int? selected;
  final Color cursor;
  final Color guide;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 0 || size.height <= 0) {
      return;
    }
    const top = 16.0;
    const bottom = 10.0;
    final plotHeight = size.height - top - bottom;
    if (plotHeight <= 0) {
      return;
    }
    var peak = 0.0;
    for (final double value in values) {
      if (value > peak) {
        peak = value;
      }
    }
    for (final double? value in previous) {
      if (value != null && value > peak) {
        peak = value;
      }
    }
    final count = values.length;
    double yOf(double value) {
      final double fraction = peak <= 0 ? 0.0 : value / peak;
      return top + (1 - fraction) * plotHeight;
    }

    Offset point(int index, double value) {
      final double x = (index + 0.5) / count * size.width;
      return Offset(x, yOf(value));
    }

    final floor = top + plotHeight;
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
    ], PulseLevelChart.previousColor.withValues(alpha: 0.72));
    _curve(canvas, <Offset?>[
      for (var index = 0; index < count; index++) point(index, values[index]),
    ], PulseLevelChart.currentColor.withValues(alpha: 0.72));
    final int? chosen = selected;
    if (chosen != null && chosen >= 0 && chosen < count) {
      final Offset current = point(chosen, values[chosen]);
      canvas.drawLine(
        Offset(current.dx, top),
        Offset(current.dx, floor),
        Paint()
          ..color = guide
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(
        current,
        4,
        Paint()..color = cursor.withValues(alpha: 0.9),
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
    for (var index = 0; index < points.length - 1; index++) {
      final Offset? from = points[index];
      final Offset? to = points[index + 1];
      if (from == null || to == null) {
        continue;
      }
      final double controlX = (from.dx + to.dx) / 2;
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(controlX, from.dy, controlX, to.dy, to.dx, to.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OutputLinePainter oldDelegate) {
    if (oldDelegate.baseline != baseline ||
        oldDelegate.cursor != cursor ||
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

class _VolumeLegend extends StatelessWidget {
  const _VolumeLegend({required this.showPrevious});

  final bool showPrevious;

  @override
  Widget build(BuildContext context) {
    if (!showPrevious) {
      return const SizedBox.shrink();
    }
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: <Widget>[
        if (showPrevious)
          _Swatch(
            color: PulseLevelChart.previousColor,
            label: l10n.performancePrevious,
            textColor: palette.onSurface,
          ),
        _Swatch(
          color: PulseLevelChart.currentColor,
          label: l10n.performanceCurrent,
          textColor: palette.onSurface,
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.textColor,
  });

  final Color color;
  final String label;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.85),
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

String _volumeText(double value) {
  if ((value - value.roundToDouble()).abs() < 0.001) {
    return value.round().toString();
  }
  final String fixed = value.toStringAsFixed(2);
  return fixed
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

TextStyle _headline(AppPalette palette) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: palette.onSurface,
  );
}

TextStyle _hint(AppPalette palette) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    height: 16 / 12,
    color: palette.onSurfaceVariant,
  );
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
