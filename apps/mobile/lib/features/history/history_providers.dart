import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/uploading_training_history_repository.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/data/file_training_history_repository.dart';
import 'package:fitness_challenge/features/history/data/sync_tracking_training_history_repository.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync_state.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final localTrainingHistoryRepositoryProvider =
    Provider<TrainingHistoryRepository>((Ref ref) {
      return FileTrainingHistoryRepository(getApplicationDocumentsDirectory);
    });

final syncTrackingTrainingHistoryRepositoryProvider =
    Provider<TrainingHistoryRepository>((Ref ref) {
      return SyncTrackingTrainingHistoryRepository(
        inner: ref.watch(localTrainingHistoryRepositoryProvider),
        syncState: ref.watch(trainingHistorySyncStateProvider),
      );
    });

final trainingHistoryRepositoryProvider = Provider<TrainingHistoryRepository>((
  Ref ref,
) {
  return UploadingTrainingHistoryRepository(
    inner: ref.watch(syncTrackingTrainingHistoryRepositoryProvider),
    upload: (SavedTraining training) async {
      final EntryRecord record = await ref.read(entryStoreProvider).load();
      final String? email = ref
          .read(accountControllerProvider)
          .asData
          ?.value
          ?.email;
      if (record.blocksTrainingUpload(email)) {
        return;
      }
      return ref.read(fitnessApiProvider).upload(<SavedTraining>[training]);
    },
  );
});

final trainingHistoryProvider = FutureProvider<List<SavedTraining>>((Ref ref) {
  ref.keepAlive();
  return ref.watch(trainingHistoryRepositoryProvider).loadAll();
});

final savedTrainingProvider = FutureProvider.family<SavedTraining?, String>((
  Ref ref,
  String id,
) {
  return ref.watch(trainingHistoryRepositoryProvider).load(id);
});
