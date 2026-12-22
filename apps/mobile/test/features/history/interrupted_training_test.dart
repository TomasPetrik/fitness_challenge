import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/interrupted_training.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime started = DateTime.utc(2026, 6, 1, 8);

  test('the end time is the last sample or the last closed stretch', () {
    final SavedTraining withSample = SavedTraining(
      id: '1',
      startedAt: started,
      endedAt: started,
      samples: <HeartRateMeasurement>[
        HeartRateMeasurement(
          bpm: 120,
          timestamp: started.add(const Duration(minutes: 4)),
        ),
      ],
      effortSpans: <EffortSpan>[
        EffortSpan(
          phase: EffortPhase.work,
          exercise: 0,
          round: 0,
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 6)),
          prescribedSeconds: 40,
        ),
      ],
    );
    expect(
      interruptedTrainingEndedAt(withSample),
      started.add(const Duration(minutes: 6)),
    );

    final SavedTraining empty = SavedTraining(
      id: '2',
      startedAt: started,
      endedAt: started,
      samples: const <HeartRateMeasurement>[],
      kind: TrainingKind.gold,
    );
    expect(interruptedTrainingEndedAt(empty), started);
  });

  test('completing an interrupted training keeps the recorded work', () {
    final SavedTraining active = SavedTraining(
      id: '3',
      startedAt: started,
      endedAt: started,
      samples: <HeartRateMeasurement>[
        HeartRateMeasurement(
          bpm: 140,
          timestamp: started.add(const Duration(minutes: 2)),
        ),
      ],
      kind: TrainingKind.strength,
    );
    final SavedTraining completed = completeInterruptedTraining(active);
    expect(completed.endedAt, started.add(const Duration(minutes: 2)));
    expect(completed.samples.single.bpm, 140);
    expect(completed.kind, TrainingKind.strength);
  });
}
