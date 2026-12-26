import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/backend/data/training_payload.dart';
import 'package:fitness_challenge/features/backend/data/training_upload_outcome.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/data/training_sync_digest.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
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

  test('the names of the exercises survive a restore', () {
    final SavedTraining training = SavedTraining(
      id: 'squat-day',
      startedAt: DateTime.utc(2026, 12, 20, 8),
      endedAt: DateTime.utc(2026, 12, 20, 9),
      samples: const <HeartRateMeasurement>[],
      kind: TrainingKind.strength,
      exerciseWeights: const <String>['20 kg', '30 kg', '100 kg'],
      exerciseMoves: const <String>[
        'strengthChin',
        'strengthDip',
        'strengthSquat',
      ],
      emomCounts: const <int>[4, 4, 2],
    );
    final Map<String, Object?> payload = trainingPayload(training);
    final SavedTraining restored = trainingFromApi(payload)!;

    expect(restored.exerciseMoves, training.exerciseMoves);
    expect(restored.emomCounts, training.emomCounts);
    expect(
      trainingDigestRow(restored)['exercise_moves'],
      training.exerciseMoves,
    );
  });

  test('restored EMOMs join by exercise although their order differs', () {
    Map<String, Object?> row(String id, int day, List<String> moves) =>
        <String, Object?>{
          'id': id,
          'kind': 'emom',
          'started_at': '2026-12-${day}T15:00:00Z',
          'ended_at': '2026-12-${day}T16:00:00Z',
          'samples': <Object>[],
          'exercise_reps': <int>[for (final String move in moves) move.length],
          'exercise_moves': moves,
          'emom_counts': <int>[10, 10, 10],
        };
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      trainingFromApi(
        row('one', 12, <String>['goldChin', 'goldSquatPull', 'goldDips']),
      )!,
      trainingFromApi(
        row('two', 14, <String>['goldChin', 'goldDips', 'goldSquatPull']),
      )!,
    ]);
    final List<ProgressMetric> lines = progress.sections.single.metrics;

    expect(lines, hasLength(3));
    for (final ProgressMetric line in lines) {
      expect(line.points, hasLength(2), reason: line.key);
      expect(line.points.first.value, line.key.length * 10);
      expect(line.points.last.value, line.key.length * 10);
    }
  });

  test('a session without names keeps the digest it had', () {
    final Map<String, Object?> row = trainingDigestRow(
      SavedTraining(
        id: 'plain',
        startedAt: DateTime.utc(2026, 12, 20, 8),
        endedAt: DateTime.utc(2026, 12, 20, 9),
        samples: const <HeartRateMeasurement>[],
      ),
    );
    expect(row, isNot(contains('exercise_moves')));
    expect(row, isNot(contains('emom_counts')));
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
