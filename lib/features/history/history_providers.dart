import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/uploading_training_history_repository.dart';
import 'package:fitness_challenge/features/history/data/file_training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final localTrainingHistoryRepositoryProvider =
    Provider<TrainingHistoryRepository>((Ref ref) {
      return FileTrainingHistoryRepository(getApplicationDocumentsDirectory);
    });

final trainingHistoryRepositoryProvider = Provider<TrainingHistoryRepository>((
  Ref ref,
) {
  return UploadingTrainingHistoryRepository(
    inner: ref.watch(localTrainingHistoryRepositoryProvider),
    upload: (SavedTraining training) {
      return ref.read(fitnessApiProvider).upload(<SavedTraining>[training]);
    },
  );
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
