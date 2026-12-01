/// A finished training shorter than this is not stored until the athlete
/// chooses to keep it.
const Duration minimumSavedTraining = Duration(minutes: 2);

/// True when [duration] is below [minimumSavedTraining].
bool trainingNeedsSaveChoice(Duration duration) {
  return duration < minimumSavedTraining;
}
