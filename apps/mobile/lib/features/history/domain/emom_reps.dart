import 'package:fitness_challenge/features/history/domain/saved_training.dart';

/// The repetition count shared by every minute, when each minute holds it.
///
/// A blank minute or two different counts means the exercise has no single
/// number. Older sessions stored that single number and multiplied it by
/// the minutes.
int? sharedMinuteReps(List<int?> minutes) {
  if (minutes.isEmpty || minutes.any((int? reps) => reps == null)) {
    return null;
  }
  final int? first = minutes.first;
  for (final int? reps in minutes) {
    if (reps != first) {
      return null;
    }
  }
  return first;
}

/// One shared count per exercise, in exercise order.
List<int?> sharedEmomReps(List<List<int?>> rows) {
  return <int?>[for (final List<int?> row in rows) sharedMinuteReps(row)];
}

/// True when at least one EMOM minute has its own repetition count.
bool emomHasMinuteReps(SavedTraining training) {
  return training.exerciseSetReps.any(
    (List<int?> row) => row.any((int? reps) => reps != null),
  );
}

/// Repetitions of one EMOM exercise.
///
/// Per-minute counts add up. An older session stored one count for every
/// minute, and the minutes multiply it. The stored count stands in when
/// the minute count was not kept.
int? emomExerciseVolume(SavedTraining training, int index) {
  if (index >= 0 && index < training.exerciseSetReps.length) {
    final List<int?> row = training.exerciseSetReps[index];
    if (row.any((int? reps) => reps != null)) {
      var sum = 0;
      for (final int? reps in row) {
        if (reps != null && reps > 0) {
          sum += reps;
        }
      }
      return sum > 0 ? sum : null;
    }
  }
  if (index < 0 || index >= training.exerciseReps.length) {
    return null;
  }
  final int? reps = training.exerciseReps[index];
  if (reps == null || reps <= 0) {
    return null;
  }
  final int minutes = index < training.emomCounts.length
      ? training.emomCounts[index]
      : 0;
  if (minutes > 0) {
    return reps * minutes;
  }
  return reps;
}
