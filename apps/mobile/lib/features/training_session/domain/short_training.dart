import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// A finished training shorter than this is not stored until the athlete
/// chooses to keep it. Speed Fit uses thirty seconds.
const Duration minimumSavedTraining = Duration(minutes: 2);

/// Speed Fit is a short effort, so half a minute is already a real attempt.
const Duration minimumSavedSpeedFit = Duration(seconds: 30);

/// True when [duration] is below the minimum kept for [kind].
bool trainingNeedsSaveChoice(
  Duration duration, {
  TrainingKind kind = TrainingKind.gold,
}) {
  final minimum = kind == TrainingKind.speedFit
      ? minimumSavedSpeedFit
      : minimumSavedTraining;
  return duration < minimum;
}
