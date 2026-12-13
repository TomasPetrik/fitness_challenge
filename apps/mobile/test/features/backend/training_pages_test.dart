import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('history download follows next_cursor until the last page', () async {
    final requested = <String?>[];
    final trainings = await readAllTrainingPages((String? cursor) async {
      requested.add(cursor);
      if (cursor == null) {
        return <String, Object?>{
          'trainings': <Object>[_training('one', '2026-11-30T10:00:00.000Z')],
          'next_cursor': 'page-2',
        };
      }
      if (cursor == 'page-2') {
        return <String, Object?>{
          'trainings': <Object>[_training('two', '2026-11-30T09:00:00.000Z')],
          'next_cursor': null,
        };
      }
      throw StateError('unexpected cursor $cursor');
    });

    expect(requested, <String?>[null, 'page-2']);
    expect(trainings.map((SavedTraining item) => item.id), <String>[
      'one',
      'two',
    ]);
    expect(trainingPagePath(null), '/api/v1/trainings?limit=20');
    expect(
      trainingPagePath('page-2'),
      '/api/v1/trainings?limit=20&cursor=page-2',
    );
  });

  test('a later page failure keeps the trainings already read', () async {
    final trainings = await readAllTrainingPages((String? cursor) async {
      if (cursor == null) {
        return <String, Object?>{
          'trainings': <Object>[_training('kept', '2026-11-30T10:00:00.000Z')],
          'next_cursor': 'page-2',
        };
      }
      throw StateError('timeout');
    });

    expect(trainings.single.id, 'kept');
  });

  test('a repeated cursor stops the walk', () async {
    var calls = 0;
    final trainings = await readAllTrainingPages((String? cursor) async {
      calls += 1;
      return <String, Object?>{
        'trainings': <Object>[
          _training('row-$calls', '2026-11-30T10:00:00.000Z'),
        ],
        'next_cursor': 'again',
      };
    });

    expect(calls, 2);
    expect(trainings, hasLength(2));
  });
}

Map<String, Object> _training(String id, String started) {
  return <String, Object>{
    'id': id,
    'started_at': started,
    'ended_at': started,
    'kind': 'gold',
    'samples': <Object>[],
  };
}
