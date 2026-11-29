import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';

void main() {
  test('records pulses only between start and stop', () async {
    final repository = FakeHeartRateRepository();
    final history = _MemoryHistory();
    final container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        trainingHistoryRepositoryProvider.overrideWithValue(history),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repository.close();
    });
    container.read(trainingSessionProvider);

    repository.measurements.add(
      HeartRateMeasurement(bpm: 90, timestamp: DateTime.utc(2026, 6, 1, 8)),
    );
    await pumpEventQueue();
    expect(container.read(trainingSessionProvider), isA<TrainingSessionIdle>());

    container.read(trainingSessionProvider.notifier).start();
    repository.measurements.add(
      HeartRateMeasurement(bpm: 140, timestamp: DateTime.utc(2026, 6, 1, 8, 1)),
    );
    await pumpEventQueue();

    final recording = container.read(trainingSessionProvider);
    expect(recording, isA<TrainingSessionRecording>());
    expect((recording as TrainingSessionRecording).samples.single.bpm, 140);

    await container.read(trainingSessionProvider.notifier).stop();
    final finished = container.read(trainingSessionProvider);
    expect(finished, isA<TrainingSessionFinished>());
    expect((finished as TrainingSessionFinished).samples.single.bpm, 140);
    expect(history.items.single.samples.single.bpm, 140);
  });
}

final class _MemoryHistory implements TrainingHistoryRepository {
  List<SavedTraining> items = <SavedTraining>[];

  @override
  Future<List<SavedTraining>> loadAll() async {
    return <SavedTraining>[
      for (final item in items)
        if (!item.isDeleted) item,
    ];
  }

  @override
  Future<List<SavedTraining>> loadDeleted() async {
    return <SavedTraining>[
      for (final item in items)
        if (item.isDeleted) item,
    ];
  }

  @override
  Future<SavedTraining?> load(String id) async {
    for (final item in items) {
      if (item.id == id && !item.isDeleted) {
        return item;
      }
    }
    return null;
  }

  @override
  Future<void> save(SavedTraining training) async {
    items.add(training);
  }

  @override
  Future<void> delete(String id) async {
    items = <SavedTraining>[
      for (final item in items)
        if (item.id == id) item.markDeleted(DateTime.utc(2026, 6)) else item,
    ];
  }
}
