import 'package:fitness_challenge/features/history/domain/manual_volume.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _started = DateTime.utc(2026, 11, 22, 15, 23);

void main() {
  test('the copied EMOM drops one or two repetitions per exercise', () {
    final SavedTraining copied = _session(
      id: earlierEmomId,
      kind: TrainingKind.emom,
      reps: const <int?>[9, 5, 17, 11, 15],
    );

    final SavedTraining eased = easedManualVolume(copied);

    expect(eased.exerciseReps, const <int?>[8, 3, 15, 10, 13]);
    expect(identical(easedManualVolume(eased), eased), isTrue);
  });

  test('the copied strength drops a plate and one or two reps', () {
    final SavedTraining copied = _session(
      id: earlierStrengthId,
      kind: TrainingKind.strength,
      weights: const <String>['35 kg', '75 kg', '160 kg'],
      sets: const <List<int?>>[
        <int?>[4, 4, 4, 4, 4],
        <int?>[4, 4, 4, 4, 4],
        <int?>[3, 3, 3, 3, 5],
      ],
    );

    final SavedTraining eased = easedManualVolume(copied);

    expect(eased.exerciseWeights, const <String>[
      '33.75 kg',
      '72.5 kg',
      '157.5 kg',
    ]);
    expect(eased.exerciseSetReps, const <List<int?>>[
      <int?>[3, 2, 3, 3, 2],
      <int?>[3, 3, 2, 3, 2],
      <int?>[2, 2, 1, 2, 4],
    ]);
    expect(identical(easedManualVolume(eased), eased), isTrue);
  });

  test('a real training keeps the numbers that were logged', () {
    final SavedTraining real = _session(
      id: '1795965792805',
      kind: TrainingKind.emom,
      reps: const <int?>[9, 5, 17, 11, 15],
    );

    expect(identical(easedManualVolume(real), real), isTrue);
  });
}

SavedTraining _session({
  required String id,
  required TrainingKind kind,
  List<int?> reps = const <int?>[],
  List<String> weights = const <String>[],
  List<List<int?>> sets = const <List<int?>>[],
}) {
  return SavedTraining(
    id: id,
    startedAt: _started,
    endedAt: _started.add(const Duration(minutes: 40)),
    samples: const [],
    kind: kind,
    exerciseReps: reps,
    exerciseWeights: weights,
    exerciseSetReps: sets,
  );
}
