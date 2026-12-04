import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/pulse_level_chart.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Peak and the pulse after the drop, for one finished training.
class PerformanceCharts extends ConsumerWidget {
  const PerformanceCharts({required this.training, super.key});

  final SavedTraining training;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_showsPerformance(training.kind)) {
      return const SizedBox.shrink();
    }
    final List<BoutPulse> pulses = boutPulses(training);
    if (pulses.isEmpty) {
      return const SizedBox.shrink();
    }
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final List<BoutPulse> ordered = pulses.toList()
      ..sort((BoutPulse a, BoutPulse b) => a.startedAt.compareTo(b.startedAt));
    final SavedTraining? previous = _previousSameKind(
      ref.watch(trainingHistoryProvider).asData?.value ??
          const <SavedTraining>[],
      training,
    );
    final List<BoutPulse> previousPulses = previous == null
        ? const <BoutPulse>[]
        : boutPulses(previous);
    final bool needsEmomPlan =
        training.kind == TrainingKind.emom &&
        _unnamed(training, ordered, previousPulses);
    final bool needsStrengthPlan =
        training.kind == TrainingKind.strength &&
        _unnamed(training, ordered, previousPulses);
    final EmomPlan? emomPlan = needsEmomPlan
        ? ref.watch(lastEmomPlanProvider).asData?.value
        : null;
    final StrengthPlan? strengthPlan = needsStrengthPlan
        ? ref.watch(lastStrengthPlanProvider).asData?.value
        : null;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.progressionPerformance.toUpperCase(),
            style: _headline(palette.onSurface),
          ),
          const SizedBox(height: 2),
          Text(l10n.progressionPerformanceHint, style: _hint(palette)),
          const SizedBox(height: 16),
          PulseLevelChart(
            pulses: ordered,
            startedAt: training.startedAt,
            endedAt: training.endedAt,
            previous: previousPulses,
            previousStartedAt: previous?.startedAt,
            exerciseNames: _exerciseNames(
              training,
              l10n,
              ordered,
              previousPulses,
              emomPlan: emomPlan,
              strengthPlan: strengthPlan,
            ),
          ),
        ],
      ),
    );
  }
}

List<String> _exerciseNames(
  SavedTraining training,
  AppLocalizations l10n,
  List<BoutPulse> pulses,
  List<BoutPulse> previous, {
  EmomPlan? emomPlan,
  StrengthPlan? strengthPlan,
}) {
  var highest = -1;
  for (final BoutPulse pulse in <BoutPulse>[...pulses, ...previous]) {
    if (pulse.exercise > highest) {
      highest = pulse.exercise;
    }
  }
  if (highest < 0) {
    return const <String>[];
  }
  return <String>[
    for (var index = 0; index <= highest; index++)
      _exerciseName(
        training,
        l10n,
        index,
        emomPlan: emomPlan,
        strengthPlan: strengthPlan,
      ),
  ];
}

bool _unnamed(
  SavedTraining training,
  List<BoutPulse> pulses,
  List<BoutPulse> previous,
) {
  for (final BoutPulse pulse in <BoutPulse>[...pulses, ...previous]) {
    if (_storedMove(training, pulse.exercise) == null) {
      return true;
    }
  }
  return false;
}

String _exerciseName(
  SavedTraining training,
  AppLocalizations l10n,
  int index, {
  EmomPlan? emomPlan,
  StrengthPlan? strengthPlan,
}) {
  final StandardMove? stored = _storedMove(training, index);
  if (stored != null) {
    return standardMoveTitle(l10n, stored);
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
  final List<StandardMove> lifts =
      (strengthPlan ?? StrengthPlan.standard()).moves;
  if (training.kind == TrainingKind.strength && index < lifts.length) {
    return standardMoveTitle(l10n, lifts[index]);
  }
  if (emomPlan != null && index < emomPlan.slots.length) {
    return standardMoveTitle(l10n, emomPlan.slots[index].move);
  }
  return l10n.exerciseNumber(index + 1);
}

StandardMove? _storedMove(SavedTraining training, int index) {
  if (index < 0 || index >= training.exerciseMoves.length) {
    return null;
  }
  final String name = training.exerciseMoves[index];
  for (final StandardMove move in StandardMove.values) {
    if (move.name == name) {
      return move;
    }
  }
  return null;
}

bool _showsPerformance(TrainingKind kind) {
  return switch (kind) {
    TrainingKind.emom ||
    TrainingKind.gold ||
    TrainingKind.silver ||
    TrainingKind.bronze ||
    TrainingKind.strength => true,
    _ => false,
  };
}

SavedTraining? _previousSameKind(
  List<SavedTraining> history,
  SavedTraining current,
) {
  SavedTraining? best;
  for (final SavedTraining other in history) {
    if (other.id == current.id ||
        other.isDeleted ||
        other.kind != current.kind ||
        !other.startedAt.isBefore(current.startedAt)) {
      continue;
    }
    if (best == null || other.startedAt.isAfter(best.startedAt)) {
      best = other;
    }
  }
  return best;
}

TextStyle _headline(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: color,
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
