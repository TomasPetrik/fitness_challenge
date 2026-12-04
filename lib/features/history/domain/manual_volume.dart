import 'package:fitness_challenge/features/history/domain/saved_training.dart';

/// The earlier EMOM and strength added by hand, one week before the real pair.
const String earlierEmomId = '1795360992805';
const String earlierStrengthId = '1795705627098';

/// Lowers the copied volume of those two sessions by a small step.
///
/// A later edit is left as written. The phone uploads local history before
/// it downloads, so this has to run first or the copy overwrites the server.
SavedTraining easedManualVolume(SavedTraining training) {
  if (training.id == earlierEmomId &&
      _repsEqual(training.exerciseReps, const <int?>[9, 5, 17, 11, 15])) {
    return training.withLoggedWork(
      exerciseReps: const <int?>[8, 3, 15, 10, 13],
    );
  }
  if (training.id == earlierStrengthId &&
      _textEqual(training.exerciseWeights, const <String>[
        '35 kg',
        '75 kg',
        '160 kg',
      ]) &&
      _setsEqual(training.exerciseSetReps, const <List<int?>>[
        <int?>[4, 4, 4, 4, 4],
        <int?>[4, 4, 4, 4, 4],
        <int?>[3, 3, 3, 3, 5],
      ])) {
    return training.withLoggedWork(
      exerciseWeights: const <String>['33.75 kg', '72.5 kg', '157.5 kg'],
      exerciseSetReps: const <List<int?>>[
        <int?>[3, 2, 3, 3, 2],
        <int?>[3, 3, 2, 3, 2],
        <int?>[2, 2, 1, 2, 4],
      ],
    );
  }
  return training;
}

bool _repsEqual(List<int?> left, List<int?> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) {
      return false;
    }
  }
  return true;
}

bool _textEqual(List<String> left, List<String> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) {
      return false;
    }
  }
  return true;
}

bool _setsEqual(List<List<int?>> left, List<List<int?>> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var index = 0; index < left.length; index++) {
    if (!_repsEqual(left[index], right[index])) {
      return false;
    }
  }
  return true;
}
