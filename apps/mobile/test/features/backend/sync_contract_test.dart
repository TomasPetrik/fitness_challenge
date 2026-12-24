import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/backend/data/training_payload.dart';
import 'package:fitness_challenge/features/backend/data/training_upload_outcome.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('required policy blocks and recommended policy does not', () {
    final required = UpdatePolicy.fromJson(<String, Object?>{
      'status': 'required',
      'min_supported_build': 5,
      'latest_build': 9,
      'latest_version': '1.0.2',
      'update_url': 'https://example.test/app',
      'message': 'Update now',
    });
    expect(required.status, UpdateStatus.required);
    expect(required.minSupportedBuild, 5);
    expect(required.latestVersion, '1.0.2');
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
    expect(payload['kind'], 'gold');
    final samples = payload['samples']! as List<Map<String, Object>>;
    expect(samples.single['bpm'], 120);
    expect(payload['exercise_reps'], isNull);

    final emom = SavedTraining(
      id: training.id,
      startedAt: training.startedAt,
      endedAt: training.endedAt,
      samples: training.samples,
      exerciseReps: const <int?>[10, null],
    );
    expect(trainingPayload(emom)['exercise_reps'], <Object?>[10, null]);
  });

  test('a server training becomes a saved session', () {
    final training = trainingFromApi(<String, Object?>{
      'id': 'session-1',
      'started_at': '2026-11-29T08:00:00.000Z',
      'ended_at': '2026-11-29T08:30:00.000Z',
      'samples': <Map<String, Object>>[
        <String, Object>{'t': '2026-11-29T08:00:00.000Z', 'bpm': 120},
      ],
    });
    expect(training, isNotNull);
    expect(training!.id, 'session-1');
    expect(training.samples.single.bpm, 120);
    expect(training.isDeleted, isFalse);
  });

  test('server updated_at is parsed from list rows', () {
    final training = trainingFromApi(<String, Object?>{
      'id': 'session-1',
      'started_at': '2026-11-29T08:00:00.000Z',
      'ended_at': '2026-11-29T08:30:00.000Z',
      'updated_at': '2026-12-24T12:57:28.876883Z',
      'samples': <Map<String, Object>>[],
    });
    expect(training?.serverUpdatedAt?.toUtc().toIso8601String(),
        '2026-12-24T12:57:28.876883Z');
  });

  test('upload results map accepted and stale rows', () {
    final outcomes = uploadOutcomesFromResponse(<String, Object?>{
      'results': <Map<String, Object?>>[
        <String, Object?>{
          'id': 'a',
          'updated_at': '2026-12-24T12:00:00.000Z',
          'accepted': true,
        },
        <String, Object?>{
          'id': 'b',
          'updated_at': '2026-12-24T13:00:00.000Z',
          'accepted': false,
        },
      ],
    });
    expect(outcomes, hasLength(2));
    expect(outcomes[1].accepted, isFalse);
  });

  test('a deleted server training stays marked deleted', () {
    final training = trainingFromApi(<String, Object?>{
      'id': 'session-1',
      'started_at': '2026-11-29T08:00:00.000Z',
      'ended_at': '2026-11-29T08:30:00.000Z',
      'deleted_at': '2026-11-29T09:00:00.000Z',
      'samples': <Map<String, Object>>[],
    });
    expect(training?.isDeleted, isTrue);
    final payload = trainingPayload(training!);
    expect(payload['deleted'], isTrue);
  });
}
