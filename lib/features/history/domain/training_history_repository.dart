import 'package:fitness_challenge/features/history/domain/saved_training.dart';

abstract interface class TrainingHistoryRepository {
  Future<List<SavedTraining>> loadAll();

  Future<List<SavedTraining>> loadDeleted();

  Future<SavedTraining?> load(String id);

  Future<void> save(SavedTraining training);

  Future<void> delete(String id);
}
