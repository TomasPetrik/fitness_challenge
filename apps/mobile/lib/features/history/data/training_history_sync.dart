import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/domain/manual_volume.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';

/// Skips guests and phones that have not finished account reconcile.
Future<void> syncTrainingHistoryWhenAllowed({
  required EntryRecord record,
  required String? signedInEmail,
  required FitnessApi api,
  required TrainingHistoryRepository local,
}) async {
  if (entryRecordBlocksAccountDataSync(record, signedInEmail)) {
    return;
  }
  await syncTrainingHistory(api: api, local: local);
}

/// Uploads every local training, including ones removed on the phone,
/// then stores the server copy without bringing a deletion back.
Future<void> syncTrainingHistory({
  required FitnessApi api,
  required TrainingHistoryRepository local,
}) async {
  try {
    await api.register();
  } on Object {
    // A later upload or download still tries with the token we already have.
  }
  try {
    final List<SavedTraining> visible = <SavedTraining>[];
    for (final SavedTraining training in await local.loadAll()) {
      final SavedTraining eased = easedManualVolume(training);
      if (!identical(eased, training)) {
        await local.save(eased, replaceLoggedWork: true);
      }
      visible.add(eased);
    }
    final deleted = await local.loadDeleted();
    await api.upload(<SavedTraining>[...visible, ...deleted]);
  } on Object {
    // Keep going so a download can still fill the list.
  }
  try {
    final remote = await api.download();
    for (final training in remote) {
      await local.save(training);
    }
  } on Object {
    // The list stays as it was stored on the phone.
  }
}
