import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_warmup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pull-up warmups round added load to 5 kg steps', () {
    final sets = strengthWarmupSets(StandardMove.strengthChin, 35);
    expect(sets, <StrengthWarmupSet>[
      const StrengthWarmupSet(repetitions: 3),
      const StrengthWarmupSet(repetitions: 3, addedLoadKg: 20),
    ]);
  });

  test('dip warmups use quarter and half of planned load', () {
    final sets = strengthWarmupSets(StandardMove.strengthDip, 80);
    expect(sets, <StrengthWarmupSet>[
      const StrengthWarmupSet(repetitions: 5),
      const StrengthWarmupSet(repetitions: 5, addedLoadKg: 20),
      const StrengthWarmupSet(repetitions: 3, addedLoadKg: 40),
    ]);
  });

  test('deadlift warmups round to 10 kg', () {
    final sets = strengthWarmupSets(StandardMove.strengthDeadlift, 150);
    expect(sets, <StrengthWarmupSet>[
      const StrengthWarmupSet(repetitions: 5, addedLoadKg: 50),
      const StrengthWarmupSet(repetitions: 4, addedLoadKg: 100),
    ]);
  });

  test('squat warmups match deadlift rounding', () {
    expect(
      strengthWarmupRoundKg(67, StandardMove.strengthSquat),
      70,
    );
    expect(strengthWarmupRoundKg(12, StandardMove.strengthChin), 10);
  });
}