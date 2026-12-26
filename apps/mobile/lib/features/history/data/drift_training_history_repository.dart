import 'package:drift/drift.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';
import 'package:fitness_challenge/features/history/data/training_details_codec.dart';
import 'package:fitness_challenge/features/history/data/training_server_clock.dart';
import 'package:fitness_challenge/features/history/data/training_sync_health.dart';
import 'package:fitness_challenge/features/history/domain/heart_rate_summary.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';

/// SQLite history. The summary query reads only `trainings`.
final class DriftTrainingHistoryRepository
    implements LocalTrainingHistoryRepository {
  DriftTrainingHistoryRepository(this._db);

  final HistoryDatabase _db;

  static const String _completed = 'completed';
  static const String _archived = 'archived';
  static const String _active = 'active';
  static const String _thisPhone = '';
  static const String _account = 'account';
  static const int _metaId = 1;

  @override
  Stream<List<TrainingSummary>> watchSummaries() {
    final SimpleSelectStatement<$TrainingsTable, Training> query =
        _db.select(_db.trainings)
          ..where(
            ($TrainingsTable row) =>
                row.state.equals(_completed) & row.deletedAtUs.isNull(),
          )
          ..orderBy(<OrderingTerm Function($TrainingsTable)>[
            ($TrainingsTable row) => OrderingTerm.desc(row.startedAtUs),
          ]);
    return query.watch().map(_summaries);
  }

  @override
  Future<Map<String, TrainingCardExtras>> loadCardExtras() async {
    final List<Training> rows = await _visibleRows();
    final Map<String, TrainingCardExtras> extras =
        <String, TrainingCardExtras>{};
    for (final Training row in rows) {
      extras[row.clientId] = TrainingCardExtras(
        samples: await _samples(row),
        effortSpans: decodeEffortSpans(await _detailsJson(row.localId)),
      );
    }
    return extras;
  }

  @override
  Future<List<SavedTraining>> loadAll() async {
    return _loadWhere(deleted: false);
  }

  @override
  Future<List<SavedTraining>> loadDeleted() async {
    return _loadWhere(deleted: true);
  }

  @override
  Future<SavedTraining?> load(String id) async {
    final Training? row = await _find(id);
    if (row == null || row.state != _completed || row.deletedAtUs != null) {
      return null;
    }
    return _read(row);
  }

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    await _db.transaction(() async {
      final Training? existing = await _find(training.id);
      SavedTraining stored = training;
      if (existing != null) {
        final SavedTraining current = await _read(existing);
        stored = _merge(
          incoming: training,
          existing: current,
          replaceLoggedWork: replaceLoggedWork,
        );
      }
      await _write(
        stored,
        existing: existing,
        state: existing?.state == _archived ? _archived : _completed,
      );
    });
  }

  @override
  Future<void> delete(String id) async {
    final Training? row = await _find(id);
    if (row == null) {
      return;
    }
    await (_db.update(
      _db.trainings,
    )..where(($TrainingsTable t) => t.localId.equals(row.localId))).write(
      TrainingsCompanion(
        deletedAtUs: Value<DateTime?>(DateTime.now().toUtc()),
        revision: Value<int>(row.revision + 1),
      ),
    );
  }

  @override
  Future<void> archive(List<SavedTraining> trainings) async {
    if (trainings.isEmpty) {
      return;
    }
    await _db.transaction(() async {
      for (final SavedTraining training in trainings) {
        final Training? existing = await _find(training.id);
        if (existing?.state == _archived) {
          continue;
        }
        await _write(training, existing: existing, state: _archived);
      }
    });
  }

  @override
  Future<void> drop(Set<String> ids) async {
    if (ids.isEmpty) {
      return;
    }
    await _db.transaction(() async {
      for (final String id in ids) {
        final Training? row = await _find(id);
        if (row == null) {
          continue;
        }
        await (_db.delete(
          _db.trainings,
        )..where(($TrainingsTable t) => t.localId.equals(row.localId))).go();
      }
    });
  }

  @override
  Future<void> erase() async {
    await _db.transaction(() async {
      await _db.delete(_db.trainings).go();
      await _db.delete(_db.historyMeta).go();
    });
  }

  @override
  Future<void> beginActive({
    required String id,
    required DateTime startedAt,
    required TrainingKind kind,
    String? cardioMode,
  }) async {
    await _db.transaction(() async {
      final Training? existing = await _find(id);
      if (existing != null && existing.state == _active) {
        return;
      }
      await _dropActiveRows();
      await _db
          .into(_db.trainings)
          .insert(
            TrainingsCompanion.insert(
              clientId: id,
              originDevice: const Value<String>(_thisPhone),
              state: _active,
              kind: kind.name,
              startedAtUs: startedAt,
              endedAtUs: const Value<DateTime?>(null),
              cardioMode: Value<String?>(cardioMode),
            ),
          );
    });
  }

  @override
  Future<int> appendActiveSamples(
    String id,
    List<HeartRateMeasurement> samples,
  ) async {
    return _db.transaction(() async {
      final Training? row = await _activeRow(id);
      if (row == null) {
        throw StateError('No active training $id');
      }
      final int stored = await _sampleCount(row.localId);
      if (samples.length <= stored) {
        return stored;
      }
      await _db.batch((Batch batch) {
        batch.insertAll(_db.heartRateSamples, <HeartRateSamplesCompanion>[
          for (var seq = stored; seq < samples.length; seq++)
            HeartRateSamplesCompanion.insert(
              trainingId: row.localId,
              seq: seq,
              offsetUs: samples[seq].timestamp
                  .toUtc()
                  .difference(row.startedAtUs.toUtc())
                  .inMicroseconds,
              bpm: samples[seq].bpm,
            ),
        ]);
      });
      return samples.length;
    });
  }

  @override
  Future<void> saveActiveDetails(SavedTraining training) async {
    await _db.transaction(() async {
      final Training? row = await _activeRow(training.id);
      if (row == null) {
        throw StateError('No active training ${training.id}');
      }
      await (_db.update(
        _db.trainings,
      )..where(($TrainingsTable t) => t.localId.equals(row.localId))).write(
        TrainingsCompanion(
          kind: Value<String>(training.kind.name),
          cardioMode: Value<String?>(training.cardioMode),
        ),
      );
      await (_db.delete(_db.trainingDetails)..where(
            ($TrainingDetailsTable details) =>
                details.trainingId.equals(row.localId),
          ))
          .go();
      final String? exercises = encodeExercises(training);
      final String? spans = encodeEffortSpans(training);
      if (exercises != null || spans != null) {
        await _db
            .into(_db.trainingDetails)
            .insert(
              TrainingDetailsCompanion.insert(
                trainingId: Value<int>(row.localId),
                exercisesJson: Value<String?>(exercises),
                effortSpansJson: Value<String?>(spans),
              ),
            );
      }
    });
  }

  @override
  Future<SavedTraining?> loadActive() async {
    final Training? row =
        await (_db.select(_db.trainings)
              ..where(
                ($TrainingsTable training) => training.state.equals(_active),
              )
              ..orderBy(<OrderingTerm Function($TrainingsTable)>[
                ($TrainingsTable training) =>
                    OrderingTerm.desc(training.startedAtUs),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      return null;
    }
    return _read(row);
  }

  @override
  Future<void> discardActive() async {
    await _db.transaction(_dropActiveRows);
  }

  Future<void> _dropActiveRows() async {
    await (_db.delete(
      _db.trainings,
    )..where(($TrainingsTable row) => row.state.equals(_active))).go();
  }

  Future<Training?> _activeRow(String clientId) async {
    final Training? row = await _find(clientId);
    if (row == null || row.state != _active) {
      return null;
    }
    return row;
  }

  Future<int> _sampleCount(int localId) async {
    final Expression<int> count = _db.heartRateSamples.seq.count();
    final TypedResult row =
        await (_db.selectOnly(_db.heartRateSamples)
              ..addColumns(<Expression<Object>>[count])
              ..where(_db.heartRateSamples.trainingId.equals(localId)))
            .getSingle();
    return row.read(count) ?? 0;
  }

  @override
  Future<List<PendingTrainingUpload>> pendingUploads() async {
    final Set<String> unsentMoves = await _db.trainingsWithUnsentMoves();
    final List<Training> rows =
        await (_db.select(_db.trainings)..where(
              ($TrainingsTable row) =>
                  row.state.equals(_completed) &
                  row.payloadPurged.equals(false) &
                  (row.revision.isBiggerThan(row.syncedRevision) |
                      row.clientId.isIn(unsentMoves)),
            ))
            .get();
    return <PendingTrainingUpload>[
      for (final Training row in rows)
        PendingTrainingUpload(
          training: await _read(row),
          revision: row.revision,
        ),
    ];
  }

  @override
  Future<int?> revisionOf(String id) async {
    final Training? row = await _find(id);
    return row?.revision;
  }

  @override
  Future<void> markSynced(
    String id,
    int revision, {
    String? fingerprint,
    DateTime? serverUpdatedAt,
  }) async {
    final Training? row = await _find(id);
    if (row == null) {
      return;
    }
    await (_db.update(
      _db.trainings,
    )..where(($TrainingsTable t) => t.localId.equals(row.localId))).write(
      TrainingsCompanion(
        syncedRevision: Value<int>(revision),
        syncedFingerprint: fingerprint == null
            ? const Value<String?>.absent()
            : Value<String?>(fingerprint),
      ),
    );
    await _db.markMovesSent(id);
    if (serverUpdatedAt != null) {
      await _db.writeServerUpdatedAt(id, serverUpdatedAt);
    }
  }

  @override
  Future<bool> applyRemote(
    SavedTraining training, {
    String? fingerprint,
  }) async {
    return _db.transaction(() async {
      final Training? existing = await _find(training.id);
      final DateTime? localServerAt = existing == null
          ? null
          : await _db.readServerUpdatedAt(training.id);
      if (existing != null &&
          training.serverUpdatedAt != null &&
          localServerAt != null &&
          training.serverUpdatedAt!.isBefore(localServerAt)) {
        final SavedTraining local = await _read(existing);
        if (!remoteReplacesCorruptHeart(local, training)) {
          return false;
        }
      }
      if (existing != null && existing.revision > existing.syncedRevision) {
        final SavedTraining local = await _read(existing);
        if (!remoteReplacesCorruptHeart(local, training)) {
          return false;
        }
      }
      if (existing != null &&
          existing.payloadPurged &&
          training.deletedAt != null) {
        return false;
      }
      await _write(
        existing == null
            ? training
            : _withKnownMoves(training, await _read(existing)),
        existing: existing,
        state: _completed,
        originDevice: existing?.originDevice ?? _account,
        synced: true,
        fingerprint: fingerprint,
      );
      if (training.serverUpdatedAt != null) {
        await _db.writeServerUpdatedAt(
          training.id,
          training.serverUpdatedAt!,
        );
      }
      return true;
    });
  }

  @override
  Future<void> confirmDelete(String id) async {
    final Training? row = await _find(id);
    if (row == null) {
      return;
    }
    await _db.transaction(() async {
      await _dropPayload(row.localId);
      await (_db.update(_db.trainings)
            ..where(($TrainingsTable t) => t.localId.equals(row.localId)))
          .write(const TrainingsCompanion(payloadPurged: Value<bool>(true)));
    });
  }

  @override
  Future<void> purgeGuestDeletedSamples(DateTime now) async {
    final DateTime cutoff = now.toUtc().subtract(const Duration(days: 30));
    final List<Training> rows =
        await (_db.select(_db.trainings)..where(
              ($TrainingsTable row) =>
                  row.deletedAtUs.isNotNull() &
                  row.deletedAtUs.isSmallerThanValue(
                    cutoff.microsecondsSinceEpoch,
                  ) &
                  row.payloadPurged.equals(false),
            ))
            .get();
    for (final Training row in rows) {
      await confirmDelete(row.clientId);
    }
  }

  @override
  Future<DateTime?> lastPullAt() async {
    final HistoryMetaData? meta =
        await (_db.select(_db.historyMeta)
              ..where(($HistoryMetaTable row) => row.id.equals(_metaId)))
            .getSingleOrNull();
    return meta?.lastPullAtUs;
  }

  @override
  Future<void> setLastPullAt(DateTime at) async {
    await _db
        .into(_db.historyMeta)
        .insertOnConflictUpdate(
          HistoryMetaCompanion.insert(
            id: const Value<int>(_metaId),
            lastPullAtUs: Value<DateTime?>(at.toUtc()),
          ),
        );
  }

  @override
  Future<Map<String, String>> syncedFingerprints() async {
    final List<Training> rows = await _db.select(_db.trainings).get();
    return <String, String>{
      for (final Training row in rows)
        if (row.syncedFingerprint != null && row.syncedFingerprint!.isNotEmpty)
          row.clientId: row.syncedFingerprint!,
    };
  }

  @override
  Future<void> applyHistoryChoice({
    required List<SavedTraining> archiveLocal,
    required Set<String> dropLocalIds,
    required List<SavedTraining> keep,
    Map<String, String?> accountCopies = const <String, String?>{},
  }) async {
    await _db.transaction(() async {
      for (final SavedTraining training in archiveLocal) {
        final Training? existing = await _find(training.id);
        if (existing?.state == _archived) {
          continue;
        }
        await _write(training, existing: existing, state: _archived);
      }
      final Set<String> archivedIds = <String>{
        for (final SavedTraining training in archiveLocal) training.id,
      };
      for (final String id in dropLocalIds) {
        if (archivedIds.contains(id)) {
          continue;
        }
        final Training? row = await _find(id);
        if (row == null) {
          continue;
        }
        await (_db.delete(
          _db.trainings,
        )..where(($TrainingsTable t) => t.localId.equals(row.localId))).go();
      }
      for (final SavedTraining training in keep) {
        final Training? existing = await _find(training.id);
        if (existing == null && accountCopies.containsKey(training.id)) {
          await applyRemote(training, fingerprint: accountCopies[training.id]);
          continue;
        }
        final SavedTraining stored = existing == null
            ? training
            : _merge(
                incoming: training,
                existing: await _read(existing),
                replaceLoggedWork: true,
              );
        await _write(
          stored,
          existing: existing,
          state: _completed,
          originDevice: existing?.originDevice ?? _thisPhone,
        );
      }
    });
  }

  Future<void> _dropPayload(int localId) async {
    await (_db.delete(_db.heartRateSamples)..where(
          ($HeartRateSamplesTable row) => row.trainingId.equals(localId),
        ))
        .go();
    await (_db.delete(
          _db.trainingDetails,
        )..where(($TrainingDetailsTable row) => row.trainingId.equals(localId)))
        .go();
  }

  Future<List<SavedTraining>> _loadWhere({required bool deleted}) async {
    final List<Training> rows =
        await (_db.select(_db.trainings)
              ..where(($TrainingsTable row) {
                final Expression<bool> visible =
                    row.state.equals(_completed) &
                    (deleted
                        ? row.deletedAtUs.isNotNull()
                        : row.deletedAtUs.isNull());
                return visible;
              })
              ..orderBy(<OrderingTerm Function($TrainingsTable)>[
                ($TrainingsTable row) => OrderingTerm.desc(row.startedAtUs),
              ]))
            .get();
    return <SavedTraining>[for (final Training row in rows) await _read(row)];
  }

  Future<List<Training>> _visibleRows() {
    return (_db.select(_db.trainings)
          ..where(
            ($TrainingsTable row) =>
                row.state.equals(_completed) & row.deletedAtUs.isNull(),
          )
          ..orderBy(<OrderingTerm Function($TrainingsTable)>[
            ($TrainingsTable row) => OrderingTerm.desc(row.startedAtUs),
          ]))
        .get();
  }

  Future<Training?> _find(String clientId) async {
    final Training? local =
        await (_db.select(_db.trainings)..where(
              ($TrainingsTable row) =>
                  row.clientId.equals(clientId) &
                  row.originDevice.equals(_thisPhone),
            ))
            .getSingleOrNull();
    if (local != null) {
      return local;
    }
    final List<Training> others = await (_db.select(
      _db.trainings,
    )..where(($TrainingsTable row) => row.clientId.equals(clientId))).get();
    if (others.isEmpty) {
      return null;
    }
    return others.first;
  }

  Future<SavedTraining> _read(Training row) async {
    final DateTime? ended = row.endedAtUs;
    final DecodedExercises exercises = decodeExercises(
      await _exercisesJson(row.localId),
    );
    final List<String> weights = exercises.exerciseWeights;
    final List<List<int?>> setReps = exercises.exerciseSetReps;
    final List<String> moves = exercises.exerciseMoves;
    return SavedTraining(
      id: row.clientId,
      startedAt: row.startedAtUs,
      endedAt: ended ?? row.startedAtUs,
      deletedAt: row.deletedAtUs,
      samples: await _samples(row),
      exerciseReps: exercises.exerciseReps,
      exerciseWeights: weights,
      exerciseSetReps: setReps,
      emomCounts: exercises.emomCounts,
      exerciseMoves: moves,
      effortSpans: decodeEffortSpans(await _detailsJson(row.localId)),
      kind: TrainingKindLabel.parseStored(
        row.kind,
        weights: weights,
        setReps: setReps,
        moves: moves,
      ),
      cardioMode: row.cardioMode,
      serverUpdatedAt: await _db.readServerUpdatedAt(row.clientId),
    );
  }

  Future<List<HeartRateMeasurement>> _samples(Training row) async {
    final List<HeartRateSample> samples =
        await (_db.select(_db.heartRateSamples)
              ..where(
                ($HeartRateSamplesTable sample) =>
                    sample.trainingId.equals(row.localId),
              )
              ..orderBy(<OrderingTerm Function($HeartRateSamplesTable)>[
                ($HeartRateSamplesTable sample) => OrderingTerm.asc(sample.seq),
              ]))
            .get();
    return List<HeartRateMeasurement>.unmodifiable(<HeartRateMeasurement>[
      for (final HeartRateSample sample in samples)
        HeartRateMeasurement(
          bpm: sample.bpm,
          timestamp: row.startedAtUs.add(
            Duration(microseconds: sample.offsetUs),
          ),
        ),
    ]);
  }

  Future<String?> _exercisesJson(int localId) async {
    final TrainingDetail? details = await _details(localId);
    return details?.exercisesJson;
  }

  Future<String?> _detailsJson(int localId) async {
    final TrainingDetail? details = await _details(localId);
    return details?.effortSpansJson;
  }

  Future<TrainingDetail?> _details(int localId) {
    return (_db.select(
          _db.trainingDetails,
        )..where(($TrainingDetailsTable row) => row.trainingId.equals(localId)))
        .getSingleOrNull();
  }

  Future<void> _write(
    SavedTraining training, {
    required Training? existing,
    required String state,
    String originDevice = _thisPhone,
    bool synced = false,
    String? fingerprint,
  }) async {
    final HeartRateSummary summary = heartRateSummary(
      training.trainingSamples,
    );
    final int localId;
    if (existing == null) {
      localId = await _db
          .into(_db.trainings)
          .insert(
            TrainingsCompanion.insert(
              clientId: training.id,
              originDevice: Value<String>(originDevice),
              state: state,
              kind: training.kind.name,
              startedAtUs: training.startedAt,
              endedAtUs: Value<DateTime?>(training.endedAt),
              deletedAtUs: Value<DateTime?>(training.deletedAt),
              cardioMode: Value<String?>(training.cardioMode),
              sampleCount: Value<int>(training.samples.length),
              avgBpm: Value<double?>(summary.averageBpm?.toDouble()),
              minBpm: Value<int?>(summary.minBpm),
              maxBpm: Value<int?>(summary.maxBpm),
              revision: const Value<int>(1),
              syncedRevision: Value<int>(synced ? 1 : 0),
              syncedFingerprint: Value<String?>(fingerprint),
            ),
          );
      if (training.serverUpdatedAt != null) {
        await _db.writeServerUpdatedAt(
          training.id,
          training.serverUpdatedAt!,
        );
      }
    } else {
      localId = existing.localId;
      await (_db.update(
        _db.trainings,
      )..where(($TrainingsTable row) => row.localId.equals(localId))).write(
        TrainingsCompanion(
          state: Value<String>(state),
          kind: Value<String>(training.kind.name),
          startedAtUs: Value<DateTime>(training.startedAt),
          endedAtUs: Value<DateTime?>(training.endedAt),
          deletedAtUs: Value<DateTime?>(training.deletedAt),
          cardioMode: Value<String?>(training.cardioMode),
          sampleCount: Value<int>(training.samples.length),
          avgBpm: Value<double?>(summary.averageBpm?.toDouble()),
          minBpm: Value<int?>(summary.minBpm),
          maxBpm: Value<int?>(summary.maxBpm),
          revision: Value<int>(
            synced ? existing.revision : existing.revision + 1,
          ),
          syncedRevision: synced
              ? Value<int>(existing.revision)
              : const Value<int>.absent(),
          syncedFingerprint: fingerprint == null
              ? const Value<String?>.absent()
              : Value<String?>(fingerprint),
          payloadPurged: const Value<bool>(false),
        ),
      );
      if (training.serverUpdatedAt != null) {
        await _db.writeServerUpdatedAt(
          training.id,
          training.serverUpdatedAt!,
        );
      }
      await (_db.delete(_db.heartRateSamples)..where(
            ($HeartRateSamplesTable row) => row.trainingId.equals(localId),
          ))
          .go();
      await (_db.delete(_db.trainingDetails)..where(
            ($TrainingDetailsTable row) => row.trainingId.equals(localId),
          ))
          .go();
    }

    await _db.batch((Batch batch) {
      batch.insertAll(_db.heartRateSamples, <HeartRateSamplesCompanion>[
        for (var seq = 0; seq < training.samples.length; seq++)
          HeartRateSamplesCompanion.insert(
            trainingId: localId,
            seq: seq,
            offsetUs: training.samples[seq].timestamp
                .toUtc()
                .difference(training.startedAt.toUtc())
                .inMicroseconds,
            bpm: training.samples[seq].bpm,
          ),
      ]);
    });

    final String? exercises = encodeExercises(training);
    final String? spans = encodeEffortSpans(training);
    if (exercises != null || spans != null) {
      await _db
          .into(_db.trainingDetails)
          .insert(
            TrainingDetailsCompanion.insert(
              trainingId: Value<int>(localId),
              exercisesJson: Value<String?>(exercises),
              effortSpansJson: Value<String?>(spans),
            ),
          );
    }
  }

  /// A server copy written by an older app has no names of the exercises.
  /// Those the phone knows stay.
  SavedTraining _withKnownMoves(SavedTraining remote, SavedTraining local) {
    if ((remote.hasExerciseMoves || !local.hasExerciseMoves) &&
        (remote.hasEmomCounts || !local.hasEmomCounts)) {
      return remote;
    }
    return SavedTraining(
      id: remote.id,
      startedAt: remote.startedAt,
      endedAt: remote.endedAt,
      samples: remote.samples,
      deletedAt: remote.deletedAt,
      exerciseReps: remote.exerciseReps,
      exerciseWeights: remote.exerciseWeights,
      exerciseSetReps: remote.exerciseSetReps,
      emomCounts: remote.hasEmomCounts ? remote.emomCounts : local.emomCounts,
      exerciseMoves: remote.hasExerciseMoves
          ? remote.exerciseMoves
          : local.exerciseMoves,
      effortSpans: remote.effortSpans,
      kind: remote.kind,
      cardioMode: remote.cardioMode,
      serverUpdatedAt: remote.serverUpdatedAt,
    );
  }

  SavedTraining _merge({
    required SavedTraining incoming,
    required SavedTraining existing,
    required bool replaceLoggedWork,
  }) {
    if (existing.isDeleted && !incoming.isDeleted) {
      return existing;
    }
    final bool keepReps =
        !replaceLoggedWork &&
        !incoming.hasExerciseReps &&
        existing.hasExerciseReps;
    final bool keepWeights =
        !replaceLoggedWork &&
        !incoming.hasExerciseWeights &&
        existing.hasExerciseWeights;
    final bool keepSets =
        !replaceLoggedWork &&
        incoming.exerciseSetReps.isEmpty &&
        existing.exerciseSetReps.isNotEmpty;
    final bool keepCounts = !incoming.hasEmomCounts && existing.hasEmomCounts;
    final bool keepMoves =
        !incoming.hasExerciseMoves && existing.hasExerciseMoves;
    final bool keepSpans =
        incoming.effortSpans.isEmpty && existing.effortSpans.isNotEmpty;
    SavedTraining stored = incoming;
    if (keepReps ||
        keepWeights ||
        keepSets ||
        keepCounts ||
        keepMoves ||
        keepSpans) {
      stored = SavedTraining(
        id: incoming.id,
        startedAt: incoming.startedAt,
        endedAt: incoming.endedAt,
        samples: incoming.samples,
        deletedAt: incoming.deletedAt ?? existing.deletedAt,
        exerciseReps: keepReps ? existing.exerciseReps : incoming.exerciseReps,
        exerciseWeights: keepWeights
            ? existing.exerciseWeights
            : incoming.exerciseWeights,
        exerciseSetReps: keepSets
            ? existing.exerciseSetReps
            : incoming.exerciseSetReps,
        emomCounts: keepCounts ? existing.emomCounts : incoming.emomCounts,
        exerciseMoves: keepMoves
            ? existing.exerciseMoves
            : incoming.exerciseMoves,
        effortSpans: keepSpans ? existing.effortSpans : incoming.effortSpans,
        kind: incoming.kind,
        cardioMode: incoming.cardioMode,
      );
    }
    final TrainingKind kind = TrainingKindLabel.keepSpecific(
      existing.kind,
      stored.kind,
    );
    final String? mode = stored.cardioMode;
    final String? cardio =
        (mode != null && mode.isNotEmpty) ||
            existing.cardioMode == null ||
            existing.cardioMode!.isEmpty
        ? mode
        : existing.cardioMode;
    if (kind == stored.kind && cardio == stored.cardioMode) {
      return stored;
    }
    return SavedTraining(
      id: stored.id,
      startedAt: stored.startedAt,
      endedAt: stored.endedAt,
      samples: stored.samples,
      deletedAt: stored.deletedAt,
      exerciseReps: stored.exerciseReps,
      exerciseWeights: stored.exerciseWeights,
      exerciseSetReps: stored.exerciseSetReps,
      emomCounts: stored.emomCounts,
      exerciseMoves: stored.exerciseMoves,
      effortSpans: stored.effortSpans,
      kind: kind,
      cardioMode: cardio,
    );
  }

  List<TrainingSummary> _summaries(List<Training> rows) {
    return <TrainingSummary>[
      for (final Training row in rows)
        TrainingSummary(
          id: row.clientId,
          startedAt: row.startedAtUs,
          endedAt: row.endedAtUs ?? row.startedAtUs,
          kind: TrainingKindLabel.parse(row.kind),
          cardioMode: row.cardioMode,
          sampleCount: row.sampleCount,
          averageBpm: row.avgBpm?.round(),
          minBpm: row.minBpm,
          maxBpm: row.maxBpm,
        ),
    ];
  }
}
