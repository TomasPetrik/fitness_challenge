import 'package:fitness_challenge/features/history/data/training_history_sync_state.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';

/// Marks trainings dirty when the phone changes them locally.
final class SyncTrackingTrainingHistoryRepository
    implements TrainingHistoryRepository {
  SyncTrackingTrainingHistoryRepository({
    required TrainingHistoryRepository inner,
    required TrainingHistorySyncState syncState,
  }) : _inner = inner,
       _syncState = syncState;

  final TrainingHistoryRepository _inner;
  final TrainingHistorySyncState _syncState;

  @override
  Future<void> delete(String id) async {
    await _inner.delete(id);
    await _syncState.markDirty(id);
  }

  @override
  Future<SavedTraining?> load(String id) => _inner.load(id);

  @override
  Future<List<SavedTraining>> loadAll() => _inner.loadAll();

  @override
  Future<List<SavedTraining>> loadDeleted() => _inner.loadDeleted();

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    await _inner.save(training, replaceLoggedWork: replaceLoggedWork);
    await _syncState.markDirty(training.id);
  }
}