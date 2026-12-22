import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';
import '../history/memory_local_history.dart';

void main() {
  test('records pulses only between start and stop', () async {
    final FakeHeartRateRepository repository = FakeHeartRateRepository();
    final MemoryLocalTrainingHistoryRepository history =
        MemoryLocalTrainingHistoryRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        localTrainingHistoryRepositoryProvider.overrideWithValue(history),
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
    await pumpEventQueue();
    expect(history.active, isNotNull);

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
    expect(finished.awaitingSaveChoice, isTrue);
    expect(history.items, isEmpty);
    expect(history.active?.samples.single.bpm, 140);

    await container.read(trainingSessionProvider.notifier).persistFinished();
    expect(history.items.single.samples.single.bpm, 140);
    expect(history.active, isNull);
    final kept = container.read(trainingSessionProvider);
    expect((kept as TrainingSessionFinished).awaitingSaveChoice, isFalse);
  });

  test('a training of at least 2 minutes is saved without asking', () async {
    final FakeHeartRateRepository repository = FakeHeartRateRepository();
    final MemoryLocalTrainingHistoryRepository history =
        MemoryLocalTrainingHistoryRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        localTrainingHistoryRepositoryProvider.overrideWithValue(history),
        trainingHistoryRepositoryProvider.overrideWithValue(history),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repository.close();
    });

    container
        .read(trainingSessionProvider.notifier)
        .start(startedAt: DateTime.now().subtract(const Duration(minutes: 2)));
    await container.read(trainingSessionProvider.notifier).stop();

    final finished = container.read(trainingSessionProvider);
    expect(finished, isA<TrainingSessionFinished>());
    expect((finished as TrainingSessionFinished).awaitingSaveChoice, isFalse);
    expect(history.items, hasLength(1));
    expect(history.active, isNull);
  });

  test('deleting a short training writes nothing', () async {
    final FakeHeartRateRepository repository = FakeHeartRateRepository();
    final MemoryLocalTrainingHistoryRepository history =
        MemoryLocalTrainingHistoryRepository();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        localTrainingHistoryRepositoryProvider.overrideWithValue(history),
        trainingHistoryRepositoryProvider.overrideWithValue(history),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repository.close();
    });

    container.read(trainingSessionProvider.notifier).start();
    await container.read(trainingSessionProvider.notifier).stop();
    container.read(trainingSessionProvider.notifier).discard();
    await pumpEventQueue();

    expect(container.read(trainingSessionProvider), isA<TrainingSessionIdle>());
    expect(history.items, isEmpty);
    expect(history.active, isNull);
  });

  test('a failed sample write keeps the live session recording', () async {
    final FakeHeartRateRepository repository = FakeHeartRateRepository();
    final MemoryLocalTrainingHistoryRepository history =
        MemoryLocalTrainingHistoryRepository(failAppend: true);
    final ProviderContainer container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        localTrainingHistoryRepositoryProvider.overrideWithValue(history),
        trainingHistoryRepositoryProvider.overrideWithValue(history),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await repository.close();
    });

    container.read(trainingSessionProvider.notifier).start();
    repository.measurements.add(
      HeartRateMeasurement(bpm: 132, timestamp: DateTime.utc(2026, 6, 1, 8, 1)),
    );
    await pumpEventQueue();
    await container.read(trainingSessionProvider.notifier).flushLive();

    final TrainingSessionState recording = container.read(
      trainingSessionProvider,
    );
    expect(recording, isA<TrainingSessionRecording>());
    expect((recording as TrainingSessionRecording).samples.single.bpm, 132);
  });
}
