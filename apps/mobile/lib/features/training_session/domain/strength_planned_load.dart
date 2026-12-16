import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_weight_parse.dart';

/// Planned working load per lift index (0 = chin, 1 = dip, 2 = third lift), in kg.
///
/// Uses the last saved strength session when available. A server training plan
/// can fill gaps later.
Map<int, double> strengthPlannedLoadsFromHistory({
  required StrengthPlan plan,
  required Iterable<SavedTraining> history,
}) {
  final SavedTraining? last = history
      .where((SavedTraining t) => t.kind == TrainingKind.strength)
      .fold<SavedTraining?>(null, (SavedTraining? best, SavedTraining t) {
        if (best == null || t.startedAt.isAfter(best.startedAt)) {
          return t;
        }
        return best;
      });
  if (last == null) {
    return const <int, double>{};
  }
  final out = <int, double>{};
  for (var index = 0; index < plan.moves.length; index++) {
    if (index >= last.exerciseWeights.length) {
      continue;
    }
    final double? kg = strengthWeightKilograms(last.exerciseWeights[index]);
    if (kg != null) {
      out[index] = kg;
    }
  }
  return out;
}

int exerciseIndexForNumber(StrengthPlan plan, int exerciseNumber) {
  return exerciseNumber - 1;
}

StandardMove? moveForExerciseNumber(StrengthPlan plan, int exerciseNumber) {
  return plan.moveAt(exerciseNumber);
}