import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/data/drift_training_history_repository.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HistoryDatabase database;
  late DriftTrainingHistoryRepository repository;

  setUp(() {
    database = HistoryDatabase(NativeDatabase.memory());
    repository = DriftTrainingHistoryRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('a change during upload stays pending', () async {
    final SavedTraining training = _training('one');
    await repository.save(training);
    final int sent = (await repository.revisionOf(training.id))!;
    await repository.save(_training('one', bpm: 140), replaceLoggedWork: true);
    await repository.markSynced(training.id, sent);

    final List<PendingTrainingUpload> pending = await repository
        .pendingUploads();
    expect(pending, hasLength(1));
    expect(pending.single.training.samples.single.bpm, 140);
  });

  test('marking one upload synced leaves the other pending', () async {
    await repository.save(_training('one'));
    await repository.save(
      _training('two', startedAt: DateTime.utc(2026, 6, 2)),
    );
    final int revision = (await repository.revisionOf('one'))!;
    await repository.markSynced('one', revision);

    final List<String> pending = <String>[
      for (final PendingTrainingUpload item
          in await repository.pendingUploads())
        item.training.id,
    ];
    expect(pending, <String>['two']);
  });

  test('a server copy does not overwrite an unsent local edit', () async {
    await repository.save(_training('one', bpm: 110));
    final int revision = (await repository.revisionOf('one'))!;
    await repository.markSynced('one', revision);
    await repository.save(_training('one', bpm: 150), replaceLoggedWork: true);

    final bool applied = await repository.applyRemote(
      _training('one', bpm: 90),
      fingerprint: 'remote',
    );
    expect(applied, isFalse);
    expect((await repository.load('one'))!.samples.single.bpm, 150);
  });

  test('a downloaded copy of this phone updates the local row', () async {
    await repository.save(_training('shared'));
    final int revision = (await repository.revisionOf('shared'))!;
    await repository.markSynced('shared', revision);

    final bool applied = await repository.applyRemote(
      _training('shared', bpm: 99),
      fingerprint: 'digest',
    );
    expect(applied, isTrue);
    expect((await repository.load('shared'))!.samples.single.bpm, 99);
    final List<QueryRow> rows = await database
        .customSelect(
          "SELECT origin_device FROM trainings WHERE client_id = 'shared'",
        )
        .get();
    expect(rows, hasLength(1));
    expect(rows.single.read<String>('origin_device'), '');
  });

  test('a server copy without names keeps those of the phone', () async {
    const List<String> moves = <String>[
      'strengthChin',
      'strengthDip',
      'strengthSquat',
    ];
    await repository.save(
      _training('squat').withLoggedWork(
        exerciseMoves: moves,
        emomCounts: const <int>[3, 3],
      ),
    );
    final int revision = (await repository.revisionOf('squat'))!;
    await repository.markSynced('squat', revision);

    await repository.applyRemote(_training('squat', bpm: 99));
    final SavedTraining kept = (await repository.load('squat'))!;
    expect(kept.samples.single.bpm, 99);
    expect(kept.exerciseMoves, moves);
    expect(kept.emomCounts, <int>[3, 3]);

    await repository.applyRemote(
      _training('squat').withLoggedWork(
        exerciseMoves: const <String>[
          'strengthChin',
          'strengthDip',
          'strengthDeadlift',
        ],
      ),
    );
    expect(
      (await repository.load('squat'))!.exerciseMoves.last,
      'strengthDeadlift',
    );
  });

  test('a training from another device is stored as account origin', () async {
    final bool inserted = await repository.applyRemote(
      _training('foreign', bpm: 101),
    );
    expect(inserted, isTrue);
    expect(await repository.pendingUploads(), isEmpty);
    final QueryRow row = await database
        .customSelect(
          "SELECT origin_device FROM trainings WHERE client_id = 'foreign'",
        )
        .getSingle();
    expect(row.read<String>('origin_device'), 'account');
  });

  test('a confirmed delete purges samples and is not uploaded again', () async {
    await repository.save(_training('gone'));
    await repository.delete('gone');
    final int revision = (await repository.revisionOf('gone'))!;
    expect(await repository.pendingUploads(), hasLength(1));

    await repository.markSynced('gone', revision);
    await repository.confirmDelete('gone');

    expect(await repository.pendingUploads(), isEmpty);
    final List<QueryRow> samples = await database
        .customSelect('SELECT seq FROM heart_rate_samples')
        .get();
    expect(samples, isEmpty);
    final QueryRow row = await database
        .customSelect(
          "SELECT payload_purged FROM trainings WHERE client_id = 'gone'",
        )
        .getSingle();
    expect(row.read<int>('payload_purged'), 1);
  });

  test('guest purge removes samples of deletions older than 30 days', () async {
    await repository.save(_training('old'));
    await repository.delete('old');
    await database.customStatement(
      "UPDATE trainings SET deleted_at_us = 1 WHERE client_id = 'old'",
    );
    await repository.purgeGuestDeletedSamples(DateTime.utc(2026, 6, 1));

    expect(await repository.pendingUploads(), isEmpty);
    final List<QueryRow> samples = await database
        .customSelect('SELECT seq FROM heart_rate_samples')
        .get();
    expect(samples, isEmpty);
  });

  test('history choice archives and keeps rows together', () async {
    final SavedTraining phone = _training('phone');
    final SavedTraining account = _training(
      'account',
      startedAt: DateTime.utc(2026, 6, 3),
    );
    await repository.save(phone);
    await repository.applyHistoryChoice(
      archiveLocal: <SavedTraining>[phone],
      dropLocalIds: <String>{phone.id},
      keep: <SavedTraining>[account],
    );

    expect(await repository.loadAll(), hasLength(1));
    expect((await repository.load('account'))!.id, 'account');
    final QueryRow archived = await database
        .customSelect("SELECT state FROM trainings WHERE client_id = 'phone'")
        .getSingle();
    expect(archived.read<String>('state'), 'archived');
  });
}

SavedTraining _training(String id, {int bpm = 120, DateTime? startedAt}) {
  final DateTime started = startedAt ?? DateTime.utc(2026, 6, 1, 8);
  return SavedTraining(
    id: id,
    startedAt: started,
    endedAt: started.add(const Duration(minutes: 8)),
    kind: TrainingKind.gold,
    samples: <HeartRateMeasurement>[
      HeartRateMeasurement(
        bpm: bpm,
        timestamp: started.add(const Duration(minutes: 1)),
      ),
    ],
  );
}
