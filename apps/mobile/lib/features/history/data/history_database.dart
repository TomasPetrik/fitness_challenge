import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:fitness_challenge/features/history/data/utc_micros_converter.dart';

part 'history_database.g.dart';

/// One finished, active, or archived training. Samples and details live in
/// their own tables so a list query does not have to read them.
@TableIndex(
  name: 'trainings_state_started_at_us',
  columns: {#state, #startedAtUs},
)
class Trainings extends Table {
  IntColumn get localId => integer().autoIncrement()();

  /// Today's training id. Sent to the server as `id`.
  TextColumn get clientId => text()();

  /// Empty when this phone recorded the training. Otherwise the origin used
  /// when the row was downloaded.
  TextColumn get originDevice => text().withDefault(const Constant(''))();

  /// `active`, `completed`, or `archived`.
  TextColumn get state => text()();

  TextColumn get kind => text()();

  TextColumn get cardioMode => text().nullable()();

  IntColumn get startedAtUs => integer().map(const UtcMicrosConverter())();

  /// Null only while [state] is `active`.
  IntColumn get endedAtUs =>
      integer().nullable().map(const UtcMicrosConverter())();

  IntColumn get deletedAtUs =>
      integer().nullable().map(const UtcMicrosConverter())();

  IntColumn get sampleCount => integer().withDefault(const Constant(0))();

  RealColumn get avgBpm => real().nullable()();

  IntColumn get minBpm => integer().nullable()();

  IntColumn get maxBpm => integer().nullable()();

  IntColumn get revision => integer().withDefault(const Constant(1))();

  IntColumn get syncedRevision => integer().withDefault(const Constant(0))();

  /// Server `sync_digest` of the last confirmed copy.
  TextColumn get syncedFingerprint => text().nullable()();

  BoolColumn get payloadPurged =>
      boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {originDevice, clientId},
  ];
}

/// Heart-rate samples in capture order. [seq] starts at 0.
class HeartRateSamples extends Table {
  IntColumn get trainingId =>
      integer().references(Trainings, #localId, onDelete: KeyAction.cascade)();

  IntColumn get seq => integer()();

  /// Microseconds from the training start. May be negative.
  IntColumn get offsetUs => integer()();

  IntColumn get bpm => integer()();

  @override
  Set<Column<Object>> get primaryKey => {trainingId, seq};

  @override
  bool get withoutRowId => true;
}

/// Logged work and effort spans, stored as the same JSON the app already uses.
class TrainingDetails extends Table {
  IntColumn get trainingId =>
      integer().references(Trainings, #localId, onDelete: KeyAction.cascade)();

  /// `exerciseReps`, `exerciseWeights`, `exerciseSetReps`, `emomCounts`,
  /// and `exerciseMoves`. Null and empty string stay distinct.
  TextColumn get exercisesJson => text().nullable()();

  TextColumn get effortSpansJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {trainingId};
}

/// One-row sync metadata that used to live in `training_history_sync_state.json`.
class HistoryMeta extends Table {
  IntColumn get id => integer()();

  IntColumn get lastPullAtUs =>
      integer().nullable().map(const UtcMicrosConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local training history. Construct with a [QueryExecutor] so tests can use
/// an in-memory database.
@DriftDatabase(
  tables: [Trainings, HeartRateSamples, TrainingDetails, HistoryMeta],
)
final class HistoryDatabase extends _$HistoryDatabase {
  HistoryDatabase(super.executor);

  /// [onUpgrade] from v1 adds this column; v2 fresh installs need it too.
  Future<void> _ensureServerUpdatedAtColumn() async {
    final List<QueryRow> rows = await customSelect(
      "SELECT name FROM pragma_table_info('trainings') "
      "WHERE name = 'server_updated_at_us'",
    ).get();
    if (rows.isNotEmpty) {
      return;
    }
    await customStatement(
      'ALTER TABLE trainings ADD COLUMN server_updated_at_us INTEGER',
    );
  }

  /// Marks trainings whose exercise names never reached the server.
  Future<void> _ensureMovesUnsentColumn() async {
    final List<QueryRow> rows = await customSelect(
      "SELECT name FROM pragma_table_info('trainings') "
      "WHERE name = 'moves_unsent'",
    ).get();
    if (rows.isNotEmpty) {
      return;
    }
    await customStatement(
      'ALTER TABLE trainings ADD COLUMN moves_unsent INTEGER NOT NULL '
      'DEFAULT 0',
    );
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (Migrator migrator, int from, int to) async {
        if (from < 2) {
          await customStatement(
            'ALTER TABLE trainings ADD COLUMN server_updated_at_us INTEGER',
          );
        }
        if (from < 3) {
          await _ensureMovesUnsentColumn();
          await customStatement(
            "UPDATE trainings SET moves_unsent = 1 WHERE state = 'completed' "
            'AND deleted_at_us IS NULL AND payload_purged = 0 '
            'AND local_id IN (SELECT training_id FROM training_details '
            "WHERE exercises_json LIKE '%\"exerciseMoves\"%' "
            "OR exercises_json LIKE '%\"emomCounts\"%')",
          );
        }
      },
      beforeOpen: (OpeningDetails details) async {
        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement('PRAGMA journal_mode = WAL');
        await customStatement('PRAGMA synchronous = NORMAL');
        await _ensureServerUpdatedAtColumn();
        await _ensureMovesUnsentColumn();
      },
    );
  }
}

/// Opens the on-disk database on a background isolate.
QueryExecutor openHistoryDatabase() {
  return driftDatabase(name: 'training_history');
}
