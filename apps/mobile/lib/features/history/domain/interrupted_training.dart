import 'package:fitness_challenge/features/history/domain/saved_training.dart';

/// End time of a training that stopped before the athlete finished it.
///
/// The last heart-rate sample or the last closed stretch wins. A session
/// with neither keeps the start time.
DateTime interruptedTrainingEndedAt(SavedTraining training) {
  DateTime? latest;
  if (training.samples.isNotEmpty) {
    latest = training.samples.last.timestamp;
  }
  for (final span in training.effortSpans) {
    if (latest == null || span.endedAt.isAfter(latest)) {
      latest = span.endedAt;
    }
  }
  return latest ?? training.startedAt;
}

/// Completes an interrupted training at [interruptedTrainingEndedAt].
SavedTraining completeInterruptedTraining(SavedTraining training) {
  return SavedTraining(
    id: training.id,
    startedAt: training.startedAt,
    endedAt: interruptedTrainingEndedAt(training),
    samples: training.samples,
    exerciseReps: training.exerciseReps,
    exerciseWeights: training.exerciseWeights,
    exerciseSetReps: training.exerciseSetReps,
    emomCounts: training.emomCounts,
    exerciseMoves: training.exerciseMoves,
    effortSpans: training.effortSpans,
    kind: training.kind,
    cardioMode: training.cardioMode,
  );
}
