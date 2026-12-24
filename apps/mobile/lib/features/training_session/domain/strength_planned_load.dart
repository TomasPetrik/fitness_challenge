import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_weight_parse.dart';

/// Planned working load per lift index (0 = chin, 1 = dip, 2 = third lift), in kg.
///
/// The week set from the training program comes first. A strength session
/// recorded after it was set wins, because it holds what was really lifted.
/// Without a program the last session is used.
Map<int, double> strengthPlannedLoads({
  required StrengthPlan plan,
  required Iterable<SavedTraining> history,
}) {
  SavedTraining? last;
  for (final SavedTraining training in history) {
    if (training.kind == TrainingKind.strength &&
        (last == null || training.startedAt.isAfter(last.startedAt))) {
      last = training;
    }
  }
  final StrengthProgramLoads? program = plan.program;
  final bool trainedSince =
      last != null &&
      (program == null || last.startedAt.isAfter(program.setAt));
  final Map<int, double> loads = <int, double>{};
  for (var index = 0; index < plan.moves.length; index++) {
    final StandardMove move = plan.moves[index];
    final double? lifted = last == null ? null : _lifted(last, index, move);
    final double? planned = program?.loadsKg[move];
    final double? load = trainedSince ? lifted ?? planned : planned ?? lifted;
    if (load != null) {
      loads[index] = load;
    }
  }
  return loads;
}

/// Null when the session had another lift in this place.
double? _lifted(SavedTraining training, int index, StandardMove move) {
  final List<String> moves = training.exerciseMoves;
  if (index >= training.exerciseWeights.length ||
      (index < moves.length && moves[index] != move.name)) {
    return null;
  }
  return strengthWeightKilograms(training.exerciseWeights[index]);
}

int exerciseIndexForNumber(StrengthPlan plan, int exerciseNumber) {
  return exerciseNumber - 1;
}

StandardMove? moveForExerciseNumber(StrengthPlan plan, int exerciseNumber) {
  return plan.moveAt(exerciseNumber);
}
