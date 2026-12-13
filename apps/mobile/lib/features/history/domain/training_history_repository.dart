import 'package:fitness_challenge/features/history/domain/saved_training.dart';

abstract interface class TrainingHistoryRepository {
  Future<List<SavedTraining>> loadAll();

  Future<List<SavedTraining>> loadDeleted();

  Future<SavedTraining?> load(String id);

  /// [replaceLoggedWork] writes repetitions and weights even when the new
  /// lists are blank. A normal save keeps numbers a later copy left out.
  Future<void> save(SavedTraining training, {bool replaceLoggedWork = false});

  Future<void> delete(String id);
}
