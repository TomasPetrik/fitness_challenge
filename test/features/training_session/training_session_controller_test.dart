import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';

void main() {
  test('records pulses only between start and stop', () async {
    final repository = FakeHeartRateRepository();
    final container = ProviderContainer(
      overrides: [heartRateRepositoryProvider.overrideWithValue(repository)],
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

    container.read(trainingSessionProvider.notifier).stop();
    final finished = container.read(trainingSessionProvider);
    expect(finished, isA<TrainingSessionFinished>());
    expect((finished as TrainingSessionFinished).samples.single.bpm, 140);
  });
}
