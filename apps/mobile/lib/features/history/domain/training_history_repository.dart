import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';

abstract interface class TrainingHistoryRepository {
  /// Visible finished trainings, without samples or logged work.
  Stream<List<TrainingSummary>> watchSummaries();

  /// Samples and effort spans for the history cards, keyed by training id.
  Future<Map<String, TrainingCardExtras>> loadCardExtras();

  Future<List<SavedTraining>> loadAll();

  Future<List<SavedTraining>> loadDeleted();

  Future<SavedTraining?> load(String id);

  /// [replaceLoggedWork] writes repetitions and weights even when the new
  /// lists are blank. A normal save keeps numbers a later copy left out.
  Future<void> save(SavedTraining training, {bool replaceLoggedWork = false});

  Future<void> delete(String id);
}

/// One completed training waiting to be uploaded, with the revision being sent.
final class PendingTrainingUpload {
  const PendingTrainingUpload({required this.training, required this.revision});

  final SavedTraining training;
  final int revision;
}

/// Phone-only history changes used when signing in or leaving an account.
abstract interface class LocalTrainingHistoryRepository
    implements TrainingHistoryRepository {
  /// Keeps these rows on the phone, outside the visible history.
  Future<void> archive(List<SavedTraining> trainings);

  /// Removes these rows without marking them deleted.
  Future<void> drop(Set<String> ids);

  /// Clears the visible phone history without telling the server.
  Future<void> erase();

  /// Completed trainings whose local revision is newer than the last upload.
  Future<List<PendingTrainingUpload>> pendingUploads();

  Future<int?> revisionOf(String id);

  /// Records that [revision] was accepted. A newer local edit stays pending.
  Future<void> markSynced(
    String id,
    int revision, {
    String? fingerprint,
    DateTime? serverUpdatedAt,
  });

  /// Writes a server copy. Returns false when a local edit is still unsent.
  Future<bool> applyRemote(SavedTraining training, {String? fingerprint});

  /// Drops samples and details after the server has accepted the deletion.
  Future<void> confirmDelete(String id);

  /// Guest cleanup: deleted trainings older than 30 days lose their samples.
  Future<void> purgeGuestDeletedSamples(DateTime now);

  Future<DateTime?> lastPullAt();

  Future<void> setLastPullAt(DateTime at);

  Future<Map<String, String>> syncedFingerprints();

  /// Archives, drops, and saves the chosen history in one transaction.
  ///
  /// [accountCopies] are the digests of kept rows that came from the account
  /// unchanged. Those new to the phone have nothing to upload.
  Future<void> applyHistoryChoice({
    required List<SavedTraining> archiveLocal,
    required Set<String> dropLocalIds,
    required List<SavedTraining> keep,
    Map<String, String?> accountCopies,
  });

  /// Opens a live training. Samples and details are written as they arrive.
  Future<void> beginActive({
    required String id,
    required DateTime startedAt,
    required TrainingKind kind,
    String? cardioMode,
  });

  /// Appends samples that are not stored yet. Returns the stored count.
  Future<int> appendActiveSamples(
    String id,
    List<HeartRateMeasurement> samples,
  );

  /// Writes closed spans and logged work for the live training.
  Future<void> saveActiveDetails(SavedTraining training);

  /// The unfinished training left on the phone, if any.
  Future<SavedTraining?> loadActive();

  /// Drops the unfinished training without writing history.
  Future<void> discardActive();
}
