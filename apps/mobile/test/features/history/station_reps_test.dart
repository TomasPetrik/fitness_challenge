import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/station_reps.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the total and the pace add the stations with a written count', () {
    final SavedTraining gold = _simulation(const <int?>[20, null, 10]);
    expect(stationTotal(gold), 30);
    // Two stations of two minutes were written down.
    expect(stationPace(gold), 7.5);
  });

  test('nothing written and other trainings have no total', () {
    expect(stationTotal(_simulation(const <int?>[])), isNull);
    expect(stationPace(_simulation(const <int?>[null, null])), isNull);
    expect(
      stationTotal(_simulation(const <int?>[10], kind: TrainingKind.speedFit)),
      isNull,
    );
  });
}

SavedTraining _simulation(
  List<int?> repetitions, {
  TrainingKind kind = TrainingKind.gold,
}) {
  final DateTime start = DateTime.utc(2026, 6, 1, 8);
  return SavedTraining(
    id: 'one',
    startedAt: start,
    endedAt: start.add(const Duration(minutes: 12)),
    samples: const <HeartRateMeasurement>[],
    kind: kind,
    exerciseReps: repetitions,
    effortSpans: <EffortSpan>[
      for (var index = 0; index < 3; index++)
        EffortSpan(
          phase: EffortPhase.work,
          exercise: index,
          round: 0,
          startedAt: start.add(Duration(minutes: 4 * index)),
          endedAt: start.add(Duration(minutes: 4 * index + 2)),
          prescribedSeconds: 120,
        ),
    ],
  );
}
