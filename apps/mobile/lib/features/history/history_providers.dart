import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/uploading_training_history_repository.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/data/drift_training_history_repository.dart';
import 'package:fitness_challenge/features/history/data/history_database_provider.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localTrainingHistoryRepositoryProvider =
    Provider<LocalTrainingHistoryRepository>((Ref ref) {
      return DriftTrainingHistoryRepository(ref.watch(historyDatabaseProvider));
    });

final trainingHistoryRepositoryProvider = Provider<TrainingHistoryRepository>((
  Ref ref,
) {
  return UploadingTrainingHistoryRepository(
    inner: ref.watch(localTrainingHistoryRepositoryProvider),
    upload: (SavedTraining training) async {
      final EntryRecord record = await ref.read(entryStoreProvider).load();
      final String? email = ref
          .read(accountControllerProvider)
          .asData
          ?.value
          ?.email;
      if (record.blocksTrainingUpload(email)) {
        return false;
      }
      await ref.read(fitnessApiProvider).upload(<SavedTraining>[training]);
      return true;
    },
  );
});

final trainingHistoryProvider = FutureProvider<List<SavedTraining>>((Ref ref) {
  ref.keepAlive();
  return ref.watch(trainingHistoryRepositoryProvider).loadAll();
});

final trainingHistorySummariesProvider = StreamProvider<List<TrainingSummary>>((
  Ref ref,
) {
  ref.keepAlive();
  return ref.watch(trainingHistoryRepositoryProvider).watchSummaries();
});

final trainingHistoryCardExtrasProvider =
    FutureProvider<Map<String, TrainingCardExtras>>((Ref ref) {
      ref.watch(trainingHistorySummariesProvider);
      return ref.watch(trainingHistoryRepositoryProvider).loadCardExtras();
    });

final savedTrainingProvider = FutureProvider.family<SavedTraining?, String>((
  Ref ref,
  String id,
) {
  return ref.watch(trainingHistoryRepositoryProvider).load(id);
});

/// Stored Speed Fit attempts of one local day, oldest first.
final speedFitAttemptsProvider = FutureProvider.autoDispose
    .family<List<SavedTraining>, DateTime>((Ref ref, DateTime day) async {
      final TrainingHistoryRepository repository = ref.watch(
        trainingHistoryRepositoryProvider,
      );
      final List<TrainingSummary> trainings = await ref.watch(
        trainingHistorySummariesProvider.future,
      );
      final List<SavedTraining?> attempts = await Future.wait(
        <Future<SavedTraining?>>[
          for (final TrainingSummary attempt in speedFitAttemptsOn(
            trainings,
            day,
          ))
            repository.load(attempt.id),
        ],
      );
      return attempts.nonNulls.toList();
    });
