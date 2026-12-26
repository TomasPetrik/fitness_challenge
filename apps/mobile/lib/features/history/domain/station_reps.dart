import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';

/// Repetitions of all stations of a standard. Null until any is written.
int? stationTotal(SavedTraining training) {
  if (standardLevelOf(training.kind) == null || !training.hasExerciseReps) {
    return null;
  }
  return training.exerciseReps.fold<int>(
    0,
    (int sum, int? reps) => sum + (reps ?? 0),
  );
}

/// Repetitions in one minute of work.
///
/// The program lengthens the stations and adds exercises, so the total grows
/// on its own. Chapter 9.10 compares repetitions per minute of work instead.
/// Only stations with a written count and a measured time are used.
double? stationPace(SavedTraining training) {
  if (stationTotal(training) == null) {
    return null;
  }
  final Map<int, Duration> work = <int, Duration>{};
  for (final EffortSpan span in training.effortSpans) {
    if (span.isWork) {
      work[span.exercise] = (work[span.exercise] ?? Duration.zero) + span.length;
    }
  }
  var reps = 0;
  var time = Duration.zero;
  for (final (int index, int? count) in training.exerciseReps.indexed) {
    final Duration? length = work[index];
    if (count != null && length != null) {
      reps += count;
      time += length;
    }
  }
  return time <= Duration.zero ? null : reps * 60000 / time.inMilliseconds;
}
