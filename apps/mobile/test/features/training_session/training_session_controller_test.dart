import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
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

  test('the minute after a Speed Fit attempt is not part of its time', () async {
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
    final TrainingSessionController controller = container.read(
      trainingSessionProvider.notifier,
    );
    controller.start(
      kind: TrainingKind.speedFit,
      startedAt: DateTime.now().subtract(const Duration(minutes: 3)),
    );
    repository.measurements.add(
      HeartRateMeasurement(bpm: 182, timestamp: DateTime.now()),
    );
    await pumpEventQueue();

    await controller.stop(
      exerciseReps: const <int?>[10],
      recovery: const Duration(minutes: 1),
    );
    TrainingSessionFinished finished() =>
        container.read(trainingSessionProvider) as TrainingSessionFinished;
    final Duration time = finished().duration;
    expect(finished().recoveryEndsAt, isNotNull);
    // The result is safe even if the app closes during the minute.
    expect(history.items.single.exerciseReps, <int?>[10]);

    repository.measurements.add(
      HeartRateMeasurement(bpm: 140, timestamp: DateTime.now()),
    );
    await pumpEventQueue();
    await controller.finishRecovery();

    expect(finished().recoveryEndsAt, isNull);
    expect(finished().duration, time);
    expect(history.items.single.duration, time);
    expect(
      history.items.single.samples.map((HeartRateMeasurement beat) => beat.bpm),
      <int>[182, 140],
    );
    expect(history.items.single.effortSpans.single.isWork, isFalse);
  });

  test('without a strap a Speed Fit attempt ends at once', () async {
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
    final TrainingSessionController controller = container.read(
      trainingSessionProvider.notifier,
    );
    controller.start(
      kind: TrainingKind.speedFit,
      startedAt: DateTime.now().subtract(const Duration(minutes: 3)),
    );
    await controller.stop(recovery: const Duration(minutes: 1));

    final TrainingSessionState state = container.read(trainingSessionProvider);
    expect((state as TrainingSessionFinished).recoveryEndsAt, isNull);
  });
}
