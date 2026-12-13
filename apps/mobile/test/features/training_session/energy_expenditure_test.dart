import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_session/domain/energy_expenditure.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final started = DateTime.utc(2026, 1, 1);

  test('a minute at 150 bpm uses Keytel and the session coefficient', () {
    final kcal = burnedKilocalories(
      kind: TrainingKind.gold,
      sex: Sex.male,
      ageYears: 30,
      weightKg: 80,
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 1)),
      samples: _steady(started, const Duration(minutes: 1), 150),
    );

    // 14.70 kcal/min × 0.9 for a standard.
    expect(kcal, 13);
  });

  test('strength scales the same heart rate down further', () {
    final standard = burnedKilocalories(
      kind: TrainingKind.gold,
      sex: Sex.male,
      ageYears: 30,
      weightKg: 80,
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 10)),
      samples: _steady(started, const Duration(minutes: 10), 150),
    );
    final strength = burnedKilocalories(
      kind: TrainingKind.strength,
      sex: Sex.male,
      ageYears: 30,
      weightKg: 80,
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 10)),
      samples: _steady(started, const Duration(minutes: 10), 150),
    );

    expect(strength, lessThan(standard!));
  });

  test('without a strap the modality sets the estimate', () {
    final bike = burnedKilocalories(
      kind: TrainingKind.cardio,
      sex: Sex.female,
      ageYears: 40,
      weightKg: 70,
      modality: CardioModality.bike,
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 30)),
      samples: const <HeartRateMeasurement>[],
    );
    final rope = burnedKilocalories(
      kind: TrainingKind.cardio,
      sex: Sex.female,
      ageYears: 40,
      weightKg: 70,
      modality: CardioModality.jumpRope,
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 30)),
      samples: const <HeartRateMeasurement>[],
    );

    // 10 MET × 70 kg × 0.5 h, and 12 MET for the rope.
    expect(bike, 350);
    expect(rope, 420);
  });

  test('missing weight leaves the calories unknown', () {
    expect(
      burnedKilocalories(
        kind: TrainingKind.emom,
        sex: Sex.male,
        ageYears: 30,
        weightKg: null,
        startedAt: started,
        endedAt: started.add(const Duration(minutes: 20)),
        samples: const <HeartRateMeasurement>[],
      ),
      isNull,
    );
  });
}

List<HeartRateMeasurement> _steady(DateTime start, Duration length, int bpm) {
  return <HeartRateMeasurement>[
    for (var second = 0; second <= length.inSeconds; second += 5)
      HeartRateMeasurement(
        bpm: bpm,
        timestamp: start.add(Duration(seconds: second)),
      ),
  ];
}
