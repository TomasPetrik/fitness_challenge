import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';

/// Saves locally first. A failed upload is retried the next time the app starts.
final class UploadingTrainingHistoryRepository
    implements TrainingHistoryRepository {
  UploadingTrainingHistoryRepository({
    required LocalTrainingHistoryRepository inner,
    required Future<bool> Function(SavedTraining training) upload,
  }) : _inner = inner,
       _upload = upload;

  final LocalTrainingHistoryRepository _inner;
  final Future<bool> Function(SavedTraining training) _upload;

  @override
  Stream<List<TrainingSummary>> watchSummaries() => _inner.watchSummaries();

  @override
  Future<Map<String, TrainingCardExtras>> loadCardExtras() =>
      _inner.loadCardExtras();

  @override
  Future<List<SavedTraining>> loadAll() => _inner.loadAll();

  @override
  Future<List<SavedTraining>> loadDeleted() => _inner.loadDeleted();

  @override
  Future<SavedTraining?> load(String id) => _inner.load(id);

  @override
  Future<void> delete(String id) async {
    await _inner.delete(id);
    final int? revision = await _inner.revisionOf(id);
    final List<SavedTraining> removed = await _inner.loadDeleted();
    for (final SavedTraining training in removed) {
      if (training.id != id || revision == null) {
        continue;
      }
      try {
        final bool uploaded = await _upload(training);
        if (uploaded) {
          await _inner.markSynced(id, revision);
          await _inner.confirmDelete(id);
        }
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
    final int? revision = await _inner.revisionOf(training.id);
    if (revision == null) {
      return;
    }
    try {
      final bool uploaded = await _upload(training);
      if (uploaded) {
        await _inner.markSynced(training.id, revision);
      }
    } on Object {
      // The phone keeps the training. The next launch uploads it again.
    }
  }
}
