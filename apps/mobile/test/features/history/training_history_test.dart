import 'package:drift/native.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/data/drift_training_history_repository.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';
import 'package:fitness_challenge/features/history/data/training_export.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final SavedTraining training = SavedTraining.recorded(
    startedAt: DateTime.utc(2026, 6, 1, 8),
    endedAt: DateTime.utc(2026, 6, 1, 8, 10),
    samples: <HeartRateMeasurement>[
      HeartRateMeasurement(bpm: 120, timestamp: DateTime.utc(2026, 6, 1, 8, 1)),
    ],
  );

  late HistoryDatabase database;
  late DriftTrainingHistoryRepository repository;

  setUp(() {
    database = HistoryDatabase(NativeDatabase.memory());
    repository = DriftTrainingHistoryRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('repetitions stay with the training', () async {
    final SavedTraining withReps = SavedTraining(
      id: training.id,
      startedAt: training.startedAt,
      endedAt: training.endedAt,
      samples: training.samples,
      exerciseReps: const <int?>[12, null, 8],
    );

    await repository.save(withReps);
    expect((await repository.load(training.id))?.exerciseReps, <int?>[
      12,
      null,
      8,
    ]);

    await repository.save(training);
    expect((await repository.load(training.id))?.exerciseReps, <int?>[
      12,
      null,
      8,
    ]);
  });

  test('emom counts stay when a later save omits them', () async {
    final SavedTraining withCounts = SavedTraining(
      id: training.id,
      startedAt: training.startedAt,
      endedAt: training.endedAt,
      samples: training.samples,
      kind: TrainingKind.emom,
      emomCounts: const <int>[10, 8],
      exerciseMoves: const <String>['goldChin', 'goldDips'],
    );

    await repository.save(withCounts);
    await repository.save(training);

    final SavedTraining? loaded = await repository.load(training.id);
    expect(loaded?.kind, TrainingKind.emom);
    expect(loaded?.emomCounts, <int>[10, 8]);
    expect(loaded?.exerciseMoves, <String>['goldChin', 'goldDips']);
  });

  test('blank strength sets stay so history can fill them in', () async {
    final SavedTraining withShape = SavedTraining(
      id: training.id,
      startedAt: training.startedAt,
      endedAt: training.endedAt,
      samples: training.samples,
      kind: TrainingKind.strength,
      exerciseMoves: const <String>[
        'strengthChin',
        'strengthDip',
        'strengthDeadlift',
      ],
      exerciseSetReps: const <List<int?>>[
        <int?>[null, null],
        <int?>[null, null],
        <int?>[null, null],
      ],
    );

    await repository.save(withShape);
    await repository.save(training);

    final SavedTraining? loaded = await repository.load(training.id);
    expect(loaded?.exerciseMoves, hasLength(3));
    expect(loaded?.exerciseSetReps, const <List<int?>>[
      <int?>[null, null],
      <int?>[null, null],
      <int?>[null, null],
    ]);
    expect(loaded?.kind, TrainingKind.strength);
  });

  test('a gold echo keeps the strength lifts', () async {
    final SavedTraining strength = SavedTraining(
      id: training.id,
      startedAt: training.startedAt,
      endedAt: training.endedAt,
      samples: training.samples,
      kind: TrainingKind.strength,
      exerciseWeights: const <String>['24 kg', '10 kg', ''],
      exerciseSetReps: const <List<int?>>[
        <int?>[6, 5, 5],
        <int?>[8, 8, 6],
        <int?>[null, null, null],
      ],
      exerciseMoves: const <String>[
        'strengthChin',
        'strengthDip',
        'strengthDeadlift',
      ],
    );

    await repository.save(strength);
    await repository.save(training);

    final SavedTraining? loaded = await repository.load(training.id);
    expect(loaded?.kind, TrainingKind.strength);
    expect(loaded?.exerciseWeights, <String>['24 kg', '10 kg', '']);
    expect(loaded?.exerciseSetReps.first, <int?>[6, 5, 5]);
  });

  test('strength lifts stored under gold are read back as strength', () async {
    await repository.save(
      SavedTraining(
        id: training.id,
        startedAt: training.startedAt,
        endedAt: training.endedAt,
        samples: training.samples,
        exerciseWeights: const <String>['24 kg', '', ''],
        exerciseSetReps: const <List<int?>>[
          <int?>[6, 5, 5],
          <int?>[],
          <int?>[],
        ],
        exerciseMoves: const <String>[
          'strengthChin',
          'strengthDip',
          'strengthDeadlift',
        ],
      ),
    );

    final SavedTraining? loaded = await repository.load(training.id);
    expect(loaded?.kind, TrainingKind.strength);
    expect(loaded?.exerciseWeights.first, '24 kg');
    expect(loaded?.exerciseSetReps.first, <int?>[6, 5, 5]);
  });

  test('an edit replaces the logged repetitions', () async {
    final SavedTraining withReps = SavedTraining(
      id: training.id,
      startedAt: training.startedAt,
      endedAt: training.endedAt,
      samples: training.samples,
      kind: TrainingKind.emom,
      exerciseReps: const <int?>[12, 8],
      emomCounts: const <int>[5, 10],
    );

    await repository.save(withReps);
    await repository.save(
      withReps.withLoggedWork(exerciseReps: const <int?>[15, null]),
      replaceLoggedWork: true,
    );

    expect((await repository.load(training.id))?.exerciseReps, <int?>[
      15,
      null,
    ]);
    expect((await repository.load(training.id))?.emomCounts, <int>[5, 10]);
  });

  test('saves a training and reads it back', () async {
    await repository.save(training);
    final SavedTraining? loaded = await repository.load(training.id);

    expect(loaded?.samples.single.bpm, 120);
    expect((await repository.loadAll()).single.id, training.id);
  });

  test(
    'a deleted training leaves the phone list and keeps a tombstone',
    () async {
      await repository.save(training);
      await repository.delete(training.id);

      expect(await repository.loadAll(), isEmpty);
      expect(await repository.load(training.id), isNull);
      expect((await repository.loadDeleted()).single.id, training.id);
      await repository.save(training);
      expect(await repository.loadAll(), isEmpty);
    },
  );

  test('erase clears visible history and archived rows', () async {
    await repository.save(training);
    await repository.archive(<SavedTraining>[training]);
    await repository.setLastPullAt(DateTime.utc(2026, 6));

    await repository.erase();

    expect(await repository.loadAll(), isEmpty);
    expect(await repository.lastPullAt(), isNull);
    expect(await database.select(database.trainings).get(), isEmpty);
  });

  test('csv and tcx contain the recorded heart rate', () {
    final String csv = encodeTrainingCsv(training);
    final String tcx = encodeTrainingTcx(training);

    expect(csv, contains('heart_rate_bpm'));
    expect(csv, contains(',120'));
    expect(tcx, contains('<HeartRateBpm><Value>120</Value></HeartRateBpm>'));
  });

  test('fit file has a valid header and checksum', () {
    final List<int> bytes = encodeTrainingFit(training);

    expect(String.fromCharCodes(bytes.sublist(8, 12)), '.FIT');
    final int stored = bytes[bytes.length - 2] | (bytes[bytes.length - 1] << 8);
    expect(_crc(bytes.sublist(0, bytes.length - 2)), stored);
    expect(bytes.contains(120), isTrue);
  });
}

int _crc(List<int> bytes) {
  const List<int> table = <int>[
    0x0000,
    0xCC01,
    0xD801,
    0x1400,
    0xF001,
    0x3C00,
    0x2800,
    0xE401,
    0xA001,
    0x6C00,
    0x7800,
    0xB401,
    0x5000,
    0x9C01,
    0x8801,
    0x4400,
  ];
  var crc = 0;
  for (final int byte in bytes) {
    var tmp = table[crc & 0xF];
    crc = (crc >> 4) & 0x0FFF;
    crc = crc ^ tmp ^ table[byte & 0xF];
    tmp = table[crc & 0xF];
    crc = (crc >> 4) & 0x0FFF;
    crc = crc ^ tmp ^ table[(byte >> 4) & 0xF];
  }
  return crc;
}
