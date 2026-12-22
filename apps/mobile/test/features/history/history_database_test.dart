import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HistoryDatabase database;

  setUp(() {
    database = HistoryDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('opens with foreign keys, and stores UTC microseconds', () async {
    final QueryRow pragma = await database
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(pragma.read<int>('foreign_keys'), 1);

    final DateTime started = DateTime.utc(2026, 6, 1, 8, 0, 0, 0, 123);
    final int localId = await database
        .into(database.trainings)
        .insert(
          TrainingsCompanion.insert(
            clientId: '1',
            state: 'completed',
            kind: 'gold',
            startedAtUs: started,
            endedAtUs: Value<DateTime>(
              started.add(const Duration(minutes: 10)),
            ),
          ),
        );

    final Training stored = await (database.select(
      database.trainings,
    )..where((Trainings t) => t.localId.equals(localId))).getSingle();
    expect(stored.startedAtUs.isUtc, isTrue);
    expect(stored.startedAtUs.microsecond, 123);
    expect(stored.originDevice, '');
    expect(stored.revision, 1);
    expect(stored.syncedRevision, 0);
    expect(stored.payloadPurged, isFalse);
  });

  test('rejects a sample whose training does not exist', () async {
    await expectLater(
      database
          .into(database.heartRateSamples)
          .insert(
            HeartRateSamplesCompanion.insert(
              trainingId: 99,
              seq: 0,
              offsetUs: 0,
              bpm: 120,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('deleting a training cascades to samples and details', () async {
    final int localId = await _insertTraining(database, clientId: 'cascade');
    await database
        .into(database.heartRateSamples)
        .insert(
          HeartRateSamplesCompanion.insert(
            trainingId: localId,
            seq: 0,
            offsetUs: -1500,
            bpm: 110,
          ),
        );
    await database
        .into(database.trainingDetails)
        .insert(
          TrainingDetailsCompanion.insert(
            trainingId: Value<int>(localId),
            exercisesJson: const Value<String>('{"exerciseReps":[null]}'),
            effortSpansJson: const Value<String>(''),
          ),
        );

    await (database.delete(
      database.trainings,
    )..where((Trainings t) => t.localId.equals(localId))).go();

    expect(await database.select(database.heartRateSamples).get(), isEmpty);
    expect(await database.select(database.trainingDetails).get(), isEmpty);
  });

  test('the same client id can exist on two origins', () async {
    await _insertTraining(database, clientId: 'same');
    await _insertTraining(database, clientId: 'same', origin: 'account');

    await expectLater(
      _insertTraining(database, clientId: 'same'),
      throwsA(isA<SqliteException>()),
    );
  });

  test('heart_rate_samples is WITHOUT ROWID', () async {
    final QueryRow row = await database
        .customSelect(
          "SELECT sql FROM sqlite_master WHERE name = 'heart_rate_samples'",
        )
        .getSingle();
    expect(row.read<String>('sql'), contains('WITHOUT ROWID'));
  });

  test('a file database uses WAL', () async {
    await database.close();
    final Directory directory = await Directory.systemTemp.createTemp(
      'history-wal',
    );
    addTearDown(() => directory.delete(recursive: true));
    final File file = File('${directory.path}/history.sqlite');
    final HistoryDatabase fileDatabase = HistoryDatabase(NativeDatabase(file));
    addTearDown(fileDatabase.close);

    final QueryRow journal = await fileDatabase
        .customSelect('PRAGMA journal_mode')
        .getSingle();
    final QueryRow sync = await fileDatabase
        .customSelect('PRAGMA synchronous')
        .getSingle();
    expect(journal.read<String>('journal_mode').toLowerCase(), 'wal');
    expect(sync.read<int>('synchronous'), 1);
  });
}

Future<int> _insertTraining(
  HistoryDatabase database, {
  required String clientId,
  String origin = '',
}) {
  final DateTime started = DateTime.utc(2026, 6, 1, 8);
  return database
      .into(database.trainings)
      .insert(
        TrainingsCompanion.insert(
          clientId: clientId,
          originDevice: Value<String>(origin),
          state: 'completed',
          kind: 'gold',
          startedAtUs: started,
          endedAtUs: Value<DateTime>(started.add(const Duration(minutes: 5))),
        ),
      );
}
