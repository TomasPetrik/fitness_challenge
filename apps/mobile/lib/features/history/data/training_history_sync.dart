import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/backend/data/training_payload.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync_state.dart';
import 'package:fitness_challenge/features/history/data/training_sync_digest.dart';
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
  required TrainingHistoryRepository local,
  required TrainingHistorySyncState syncState,
  bool preferLightPull = false,
}) async {
  if (entryRecordBlocksAccountDataSync(record, signedInEmail)) {
    return;
  }
  await syncTrainingHistory(
    api: api,
    local: local,
    syncState: syncState,
    preferLightPull: preferLightPull,
  );
}

/// Uploads dirty rows, then pulls only new or changed trainings from the server.
Future<void> syncTrainingHistory({
  required FitnessApi api,
  required TrainingHistoryRepository local,
  required TrainingHistorySyncState syncState,
  bool preferLightPull = false,
}) async {
  final TrainingHistorySyncState state = syncState;
  try {
    await api.register();
  } on Object {
    // A later upload or download still tries with the token we already have.
  }
  try {
    await _uploadDirty(api: api, local: local, state: state);
  } on Object {
    // Keep going so a download can still fill the list.
  }
  try {
    final TrainingHistorySyncSnapshot snap = await state.read();
    final List<SavedTraining> localVisible = await local.loadAll();
    final bool lightPull =
        preferLightPull &&
        (snap.digests.isNotEmpty || localVisible.isNotEmpty);
    final bool due =
        snap.lastPullAt == null ||
        DateTime.now().difference(snap.lastPullAt!) >= trainingHistoryPullInterval;
    if (!lightPull || due || snap.dirtyIds.isNotEmpty) {
      if (lightPull) {
        await _pullLight(api: api, local: local, state: state, snap: snap);
      } else {
        await _pullFull(api: api, local: local, state: state);
      }
    }
  } on Object {
    // The list stays as it was stored on the phone.
  }
}

Future<void> _uploadDirty({
  required FitnessApi api,
  required TrainingHistoryRepository local,
  required TrainingHistorySyncState state,
}) async {
  final TrainingHistorySyncSnapshot snap = await state.read();
  if (snap.dirtyIds.isEmpty) {
    return;
  }
  final Map<String, SavedTraining> byId = <String, SavedTraining>{
    for (final SavedTraining training in await local.loadAll())
      training.id: easedManualVolume(training),
    for (final SavedTraining training in await local.loadDeleted())
      training.id: training,
  };
  final List<SavedTraining> batch = <SavedTraining>[
    for (final String id in snap.dirtyIds)
      if (byId[id] != null) byId[id]!,
  ];
  if (batch.isEmpty) {
    await state.clearDirty(snap.dirtyIds);
    return;
  }
  for (final SavedTraining training in batch) {
    final SavedTraining eased = easedManualVolume(training);
    if (!identical(eased, training)) {
      await local.save(eased, replaceLoggedWork: true);
    }
  }
  await api.upload(batch);
  await state.clearDirty(batch.map((SavedTraining t) => t.id));
}

Future<void> _pullFull({
  required FitnessApi api,
  required TrainingHistoryRepository local,
  required TrainingHistorySyncState state,
}) async {
  final Map<String, String> digests = <String, String>{};
  String? cursor;
  final Set<String> seenCursors = <String>{};
  for (var page = 0; page < 1000; page++) {
    final Map<String, Object?> response = await api.fetchTrainingPage(
      cursor: cursor,
      omitSamples: false,
    );
    await _applyTrainingPage(
      response: response,
      local: local,
      state: state,
      digests: digests,
    );
    final Object? next = response['next_cursor'];
    if (next is! String || next.isEmpty || !seenCursors.add(next)) {
      break;
    }
    cursor = next;
  }
  final TrainingHistorySyncSnapshot snap = await state.read();
  await state.write(
    snap.copyWith(
      lastPullAt: DateTime.now().toUtc(),
      digests: <String, String>{...snap.digests, ...digests},
    ),
  );
}

Future<void> _pullLight({
  required FitnessApi api,
  required TrainingHistoryRepository local,
  required TrainingHistorySyncState state,
  required TrainingHistorySyncSnapshot snap,
}) async {
  final Map<String, String> digests = Map<String, String>.from(snap.digests);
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
        if (digests[id] == remoteDigest) {
          continue;
        }
        final SavedTraining? full = await api.fetchTraining(id);
        if (full == null) {
          continue;
        }
        await local.save(full);
        await state.clearDirty(<String>[id]);
        digests[id] = remoteDigest;
      }
    }
    final Object? next = response['next_cursor'];
    if (next is! String || next.isEmpty || !seenCursors.add(next)) {
      break;
    }
    cursor = next;
  }
  final TrainingHistorySyncSnapshot after = await state.read();
  await state.write(
    after.copyWith(lastPullAt: DateTime.now().toUtc(), digests: digests),
  );
}

Future<void> _applyTrainingPage({
  required Map<String, Object?> response,
  required TrainingHistoryRepository local,
  required TrainingHistorySyncState state,
  required Map<String, String> digests,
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
    await local.save(training);
    await state.clearDirty(<String>[training.id]);
    final Object? digest = row['sync_digest'];
    if (digest is String && digest.isNotEmpty) {
      digests[training.id] = digest;
    }
  }
}