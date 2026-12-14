import 'package:fitness_challenge/features/history/data/training_sync_digest.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('trainingSyncDigest matches Go json.Marshal key order', () {
    final Map<String, Object?> row = <String, Object?>{
      'id': 'abc',
      'started_at': '2026-11-30T10:00:00Z',
      'ended_at': '2026-11-30T10:30:00Z',
      'deleted_at': null,
      'exercise_reps': <Object?>[12, 10],
      'kind': 'gold',
      'samples': <Map<String, Object>>[
        <String, Object>{
          't': '2026-11-30T10:00:01Z',
          'bpm': 120,
        },
      ],
    };
    final String a = trainingSyncDigest(row);
    final String b = trainingSyncDigest(<String, Object?>{
      'samples': <Map<String, Object>>[
        <String, Object>{
          't': '2026-11-30T10:00:01Z',
          'bpm': 120,
        },
      ],
      'kind': 'gold',
      'id': 'abc',
      'ended_at': '2026-11-30T10:30:00Z',
      'deleted_at': null,
      'started_at': '2026-11-30T10:00:00Z',
      'exercise_reps': <Object?>[12, 10],
    });
    expect(a, isNotEmpty);
    expect(a, b);
  });
}