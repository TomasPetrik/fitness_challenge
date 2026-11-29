import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/backend/data/training_payload.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('required policy blocks and recommended policy does not', () {
    final required = UpdatePolicy.fromJson(<String, Object?>{
      'status': 'required',
      'min_supported_build': 5,
      'latest_build': 9,
      'update_url': 'https://example.test/app',
      'message': 'Update now',
    });
    expect(required.status, UpdateStatus.required);
    expect(required.minSupportedBuild, 5);
    expect(required.updateUrl, 'https://example.test/app');

    final recommended = UpdatePolicy.fromJson(<String, Object?>{
      'status': 'recommended',
      'min_supported_build': 5,
      'latest_build': 9,
    });
    expect(recommended.status, UpdateStatus.recommended);
    expect(recommended.message, isEmpty);
  });

  test('training payload keeps the session the admin history shows', () {
    final training = SavedTraining(
      id: 'session-1',
      startedAt: DateTime.utc(2026, 11, 29, 8),
      endedAt: DateTime.utc(2026, 11, 29, 8, 30),
      samples: <HeartRateMeasurement>[
        HeartRateMeasurement(
          bpm: 120,
          timestamp: DateTime.utc(2026, 11, 29, 8),
        ),
      ],
    );
    final payload = trainingPayload(training);
    expect(payload['id'], 'session-1');
    final samples = payload['samples']! as List<Map<String, Object>>;
    expect(samples.single['bpm'], 120);
  });
}
