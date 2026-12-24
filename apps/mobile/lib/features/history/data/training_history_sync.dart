import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/backend/data/training_payload.dart';
import 'package:fitness_challenge/features/backend/data/training_upload_outcome.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/data/training_sync_digest.dart';
import 'package:fitness_challenge/features/history/data/training_sync_health.dart';
import 'package:fitness_challenge/features/history/domain/manual_volume.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';

/// Minimum time between incremental server walks on foreground resume.
const Duration trainingHistoryPullInterval = Duration(minutes: 15);

/// Skips guests and phones that have not finished account reconcile.
Future<void> syncTrainingHistoryWhenAllowed({
  required EntryRecord record,
  required String? signedInEmail,
  required FitnessApi api,
  required LocalTrainingHistoryRepository local,
  bool preferLightPull = false,
}) async {
  if (entryRecordBlocksAccountDataSync(record, signedInEmail)) {
    return;
  }
  await syncTrainingHistory(
    api: api,
    local: local,
    preferLightPull: preferLightPull,
  );
}

/// Uploads pending rows, then pulls only new or changed trainings.
Future<void> syncTrainingHistory({
  required FitnessApi api,
  required LocalTrainingHistoryRepository local,
  bool preferLightPull = false,
}) async {
  try {
    await api.register();
  } on Object {
    // A later upload or download still tries with the token we already have.
  }
  try {
    final Map<String, String> fingerprints = await local.syncedFingerprints();
    final List<SavedTraining> localVisible = await local.loadAll();
    final DateTime? lastPull = await local.lastPullAt();
    final bool lightPull =
        preferLightPull && (fingerprints.isNotEmpty || localVisible.isNotEmpty);
    final bool due =
        lastPull == null ||
        DateTime.now().difference(lastPull) >= trainingHistoryPullInterval;
    final bool pending = (await local.pendingUploads()).isNotEmpty;
    if (!lightPull || due || pending) {
      if (lightPull) {
        await _pullLight(api: api, local: local, fingerprints: fingerprints);
      } else {
        await _pullFull(api: api, local: local);
      }
    }
  } on Object {
    // The list stays as it was stored on the phone.
  }
  await uploadPendingTrainings(api: api, local: local);
}

/// Uploads each pending training on its own. One failure does not stop the rest.
Future<void> uploadPendingTrainings({
  required FitnessApi api,
  required LocalTrainingHistoryRepository local,
}) async {
  final List<PendingTrainingUpload> pending = await local.pendingUploads();
  for (final PendingTrainingUpload item in pending) {
    try {
      final SavedTraining eased = easedManualVolume(item.training);
      if (!identical(eased, item.training)) {
        await local.save(eased, replaceLoggedWork: true);
      }
      if (hasCorruptHeartSamples(eased)) {
        final SavedTraining? remote = await api.fetchTraining(eased.id);
        if (remote != null) {
          await local.applyRemote(
            remote,
            fingerprint: trainingSyncDigest(trainingDigestRow(remote)),
          );
        }
        continue;
      }
      final SavedTraining? stored = await local.load(item.training.id);
      final SavedTraining uploadBody = stored == null
          ? eased
          : SavedTraining(
              id: eased.id,
              startedAt: eased.startedAt,
              endedAt: eased.endedAt,
              samples: eased.samples,
              exerciseReps: eased.exerciseReps,
              exerciseWeights: eased.exerciseWeights,
              exerciseSetReps: eased.exerciseSetReps,
              emomCounts: eased.emomCounts,
              exerciseMoves: eased.exerciseMoves,
              effortSpans: eased.effortSpans,
              kind: eased.kind,
              cardioMode: eased.cardioMode,
              deletedAt: eased.deletedAt,
              serverUpdatedAt: stored.serverUpdatedAt,
            );
      final int revision =
          await local.revisionOf(item.training.id) ?? item.revision;
      final List<TrainingUploadOutcome> outcomes = await api.upload(
        <SavedTraining>[uploadBody],
      );
      for (final TrainingUploadOutcome outcome in outcomes) {
        if (outcome.id != item.training.id) {
          continue;
        }
        if (outcome.accepted) {
          await local.markSynced(
            item.training.id,
            revision,
            serverUpdatedAt: outcome.updatedAt,
          );
          if (eased.isDeleted) {
            await local.confirmDelete(eased.id);
          }
          break;
        }
        final SavedTraining? remote = await api.fetchTraining(outcome.id);
        if (remote != null) {
          final String digest = trainingSyncDigest(trainingDigestRow(remote));
          await local.applyRemote(remote, fingerprint: digest);
        }
        break;
      }
    } on Object {
      // This training stays pending. The next one still uploads.
    }
  }
}

Future<void> _pullFull({
  required FitnessApi api,
  required LocalTrainingHistoryRepository local,
}) async {
  String? cursor;
  final Set<String> seenCursors = <String>{};
  for (var page = 0; page < 1000; page++) {
    final Map<String, Object?> response = await api.fetchTrainingPage(
      cursor: cursor,
      omitSamples: false,
    );
    await _applyTrainingPage(response: response, local: local);
    final Object? next = response['next_cursor'];
    if (next is! String || next.isEmpty || !seenCursors.add(next)) {
      break;
    }
    cursor = next;
  }
  await local.setLastPullAt(DateTime.now().toUtc());
}

Future<void> _pullLight({
  required FitnessApi api,
  required LocalTrainingHistoryRepository local,
  required Map<String, String> fingerprints,
}) async {
  String? cursor;
  final Set<String> seenCursors = <String>{};
  for (var page = 0; page < 1000; page++) {
    final Map<String, Object?> response = await api.fetchTrainingPage(
      cursor: cursor,
      omitSamples: true,
    );
    final Object? raw = response['trainings'];
    if (raw is List) {
      for (final Object? item in raw) {
        if (item is! Map) {
          continue;
        }
        final Map<String, Object?> row = Map<String, Object?>.from(item);
        final Object? id = row['id'];
        if (id is! String || id.isEmpty) {
          continue;
        }
        final String remoteDigest = row['sync_digest'] is String
            ? row['sync_digest']! as String
            : trainingSyncDigest(row);
        if (fingerprints[id] == remoteDigest) {
          continue;
        }
        final SavedTraining? full = await api.fetchTraining(id);
        if (full == null) {
          continue;
        }
        final bool applied = await local.applyRemote(
          full,
          fingerprint: remoteDigest,
        );
        if (applied) {
          fingerprints[id] = remoteDigest;
        }
      }
    }
    final Object? next = response['next_cursor'];
    if (next is! String || next.isEmpty || !seenCursors.add(next)) {
      break;
    }
    cursor = next;
  }
  await local.setLastPullAt(DateTime.now().toUtc());
}

Future<void> _applyTrainingPage({
  required Map<String, Object?> response,
  required LocalTrainingHistoryRepository local,
}) async {
  final Object? raw = response['trainings'];
  if (raw is! List) {
    return;
  }
  for (final Object? item in raw) {
    if (item is! Map) {
      continue;
    }
    final Map<String, Object?> row = Map<String, Object?>.from(item);
    final SavedTraining? training = trainingFromApi(row);
    if (training == null) {
      continue;
    }
    final Object? digest = row['sync_digest'];
    await local.applyRemote(
      training,
      fingerprint: digest is String && digest.isNotEmpty ? digest : null,
    );
  }
}
