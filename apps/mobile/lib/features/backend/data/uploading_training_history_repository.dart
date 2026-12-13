import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';

/// Saves locally first. A failed upload is retried the next time the app starts.
final class UploadingTrainingHistoryRepository
    implements TrainingHistoryRepository {
  UploadingTrainingHistoryRepository({
    required TrainingHistoryRepository inner,
    required Future<void> Function(SavedTraining training) upload,
  }) : _inner = inner,
       _upload = upload;

  final TrainingHistoryRepository _inner;
  final Future<void> Function(SavedTraining training) _upload;

  @override
  Future<List<SavedTraining>> loadAll() => _inner.loadAll();

  @override
  Future<List<SavedTraining>> loadDeleted() => _inner.loadDeleted();

  @override
  Future<SavedTraining?> load(String id) => _inner.load(id);

  @override
  Future<void> delete(String id) async {
    await _inner.delete(id);
    final removed = await _inner.loadDeleted();
    for (final training in removed) {
      if (training.id != id) {
        continue;
      }
      try {
        await _upload(training);
      } on Object {
        // The tombstone stays on the phone and is sent on the next sync.
      }
      return;
    }
  }

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    await _inner.save(training, replaceLoggedWork: replaceLoggedWork);
    try {
      await _upload(training);
    } on Object {
      // The phone keeps the training. The next launch uploads it again.
    }
  }
}
