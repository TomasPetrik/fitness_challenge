import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// One exercise on the EMOM output chart.
class EmomOutputBar {
  const EmomOutputBar({required this.label, required this.value});

  final String label;

  /// Repetitions managed in one minute, times the EMOM count of this exercise.
  final int value;
}

/// Output of every EMOM exercise: reps in one minute × that exercise's minutes.
///
/// [plan] fills counts and names for a session saved before they were stored.
List<EmomOutputBar> emomOutputBars(
  SavedTraining training,
  AppLocalizations l10n, {
  EmomPlan? plan,
}) {
  if (training.kind != TrainingKind.emom || !training.hasExerciseReps) {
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
  final moves = training.hasExerciseMoves
      ? training.exerciseMoves
      : fromPlan
      ? <String>[for (final slot in plan.slots) slot.move.name]
      : const <String>[];
  final length = training.exerciseReps.length > counts.length
      ? counts.length
      : training.exerciseReps.length;
  return <EmomOutputBar>[
    for (var index = 0; index < length; index++)
      if (counts[index] > 0)
        EmomOutputBar(
          label: _exerciseLabel(l10n, moves, index),
          value: (training.exerciseReps[index] ?? 0) * counts[index],
        ),
  ];
}

String _exerciseLabel(AppLocalizations l10n, List<String> moves, int index) {
  if (index < moves.length) {
    final move = _moveNamed(moves[index]);
    if (move != null) {
      return standardMoveTitle(l10n, move);
    }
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

/// Line of EMOM output, one point per exercise.
class EmomOutputChart extends StatelessWidget {
  const EmomOutputChart({required this.bars, super.key});

  final List<EmomOutputBar> bars;

  static const double _plotHeight = 148;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final mark = protocolMarkColor(TrainingKind.emom, palette);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.detailOutput.toUpperCase(), style: _headline(palette)),
        const SizedBox(height: 2),
        Text(l10n.detailOutputHint, style: _hint(palette)),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            for (final bar in bars)
              Expanded(
                child: Text(
                  '${bar.value}',
                  textAlign: TextAlign.center,
                  style: _value(mark),
                ),
              ),
          ],
        ),
        SizedBox(
          height: _plotHeight,
          width: double.infinity,
          child: CustomPaint(
            painter: _OutputLinePainter(
              values: <int>[for (final bar in bars) bar.value],
              color: mark,
              baseline: palette.outline.withValues(alpha: 0.45),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final bar in bars)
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

class _OutputLinePainter extends CustomPainter {
  const _OutputLinePainter({
    required this.values,
    required this.color,
    required this.baseline,
  });

  final List<int> values;
  final Color color;
  final Color baseline;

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
    var peak = 0;
    for (final value in values) {
      if (value > peak) {
        peak = value;
      }
    }
    final count = values.length;
    Offset at(int index) {
      final x = (index + 0.5) / count * size.width;
      final fraction = peak <= 0 ? 0.0 : values[index] / peak;
      final y = top + (1 - fraction) * plotHeight;
      return Offset(x, y);
    }

    final floor = top + plotHeight;
    canvas.drawLine(
      Offset(0, floor),
      Offset(size.width, floor),
      Paint()
        ..color = baseline
        ..strokeWidth = 1,
    );
    if (count > 1) {
      final path = Path()..moveTo(at(0).dx, at(0).dy);
      for (var index = 1; index < count; index++) {
        final point = at(index);
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    final dot = Paint()..color = color;
    for (var index = 0; index < count; index++) {
      canvas.drawCircle(at(index), 4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _OutputLinePainter oldDelegate) {
    if (oldDelegate.color != color ||
        oldDelegate.baseline != baseline ||
        oldDelegate.values.length != values.length) {
      return true;
    }
    for (var index = 0; index < values.length; index++) {
      if (oldDelegate.values[index] != values[index]) {
        return true;
      }
    }
    return false;
  }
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
