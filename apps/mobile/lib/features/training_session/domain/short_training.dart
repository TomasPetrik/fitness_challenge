import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// A finished training shorter than this is not stored until the athlete
/// chooses to keep it. Speed Fit has its own minimum.
const Duration minimumSavedTraining = Duration(minutes: 2);

/// Speed Fit without repetitions from the program. It equals ten repetitions.
const Duration minimumSavedSpeedFit = Duration(seconds: 30);

/// Shortest believable time for one Speed Fit repetition count: fifteen
/// seconds for five, thirty for ten, and the same pace for the others.
const Duration _speedFitRepetition = Duration(seconds: 3);

/// Minimum of a Speed Fit attempt with [repetitions] at each stop.
Duration minimumSpeedFitAttempt(int? repetitions) {
  return repetitions == null
      ? minimumSavedSpeedFit
      : _speedFitRepetition * repetitions;
}

/// Minimum kept without a question for [kind].
Duration minimumSavedLength(TrainingKind kind) {
  return kind == TrainingKind.speedFit
      ? minimumSavedSpeedFit
      : minimumSavedTraining;
}

/// True when [duration] is below [minimum], or below the one of [kind].
bool trainingNeedsSaveChoice(
  Duration duration, {
  TrainingKind kind = TrainingKind.gold,
  Duration? minimum,
}) {
  return duration < (minimum ?? minimumSavedLength(kind));
}
