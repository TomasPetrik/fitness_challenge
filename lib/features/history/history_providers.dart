import 'package:fitness_challenge/features/history/data/file_training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final trainingHistoryRepositoryProvider = Provider<TrainingHistoryRepository>((
  Ref ref,
) {
  return FileTrainingHistoryRepository(getApplicationDocumentsDirectory);
});

final trainingHistoryProvider = FutureProvider<List<SavedTraining>>((Ref ref) {
  return ref.watch(trainingHistoryRepositoryProvider).loadAll();
});

final savedTrainingProvider = FutureProvider.family<SavedTraining?, String>((
  Ref ref,
  String id,
) {
  return ref.watch(trainingHistoryRepositoryProvider).load(id);
});
