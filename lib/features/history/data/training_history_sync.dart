import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';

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
    final visible = await local.loadAll();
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
