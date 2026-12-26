import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';

/// In-memory history for tests that start a live session.
final class MemoryLocalTrainingHistoryRepository
    implements LocalTrainingHistoryRepository {
  MemoryLocalTrainingHistoryRepository({this.failAppend = false});

  final bool failAppend;
  final List<SavedTraining> items = <SavedTraining>[];
  SavedTraining? active;

  @override
  Stream<List<TrainingSummary>> watchSummaries() async* {
    yield <TrainingSummary>[
      for (final SavedTraining item in await loadAll())
        TrainingSummary.fromSaved(item),
    ];
  }

  @override
  Future<Map<String, TrainingCardExtras>> loadCardExtras() async {
    return <String, TrainingCardExtras>{
      for (final SavedTraining item in await loadAll())
        item.id: TrainingCardExtras(
          samples: item.samples,
          effortSpans: item.effortSpans,
        ),
    };
  }

  @override
  Future<List<SavedTraining>> loadAll() async {
    return <SavedTraining>[
      for (final SavedTraining item in items)
        if (!item.isDeleted) item,
    ];
  }

  @override
  Future<List<SavedTraining>> loadDeleted() async {
    return <SavedTraining>[
      for (final SavedTraining item in items)
        if (item.isDeleted) item,
    ];
  }

  @override
  Future<SavedTraining?> load(String id) async {
    for (final SavedTraining item in items) {
      if (item.id == id && !item.isDeleted) {
        return item;
      }
    }
    return null;
  }

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    active = null;
    final int index = items.indexWhere(
      (SavedTraining item) => item.id == training.id,
    );
    if (index < 0) {
      items.add(training);
      return;
    }
    items[index] = training;
  }

  @override
  Future<void> delete(String id) async {
    final int index = items.indexWhere((SavedTraining item) => item.id == id);
    if (index < 0) {
      return;
    }
    items[index] = items[index].markDeleted(DateTime.now().toUtc());
  }

  @override
  Future<void> archive(List<SavedTraining> trainings) async {}

  @override
  Future<void> drop(Set<String> ids) async {
    items.removeWhere((SavedTraining item) => ids.contains(item.id));
  }

  @override
  Future<void> erase() async {
    items.clear();
    active = null;
  }

  @override
  Future<List<PendingTrainingUpload>> pendingUploads() async {
    return const <PendingTrainingUpload>[];
  }

  @override
  Future<int?> revisionOf(String id) async => 1;

  @override
  Future<void> markSynced(
    String id,
    int revision, {
    String? fingerprint,
    DateTime? serverUpdatedAt,
  }) async {}

  @override
  Future<bool> applyRemote(
    SavedTraining training, {
    String? fingerprint,
  }) async {
    await save(training);
    return true;
  }

  @override
  Future<void> confirmDelete(String id) async {}

  @override
  Future<void> purgeGuestDeletedSamples(DateTime now) async {}

  @override
  Future<DateTime?> lastPullAt() async => null;

  @override
  Future<void> setLastPullAt(DateTime at) async {}

  @override
  Future<Map<String, String>> syncedFingerprints() async {
    return const <String, String>{};
  }

  @override
  Future<void> applyHistoryChoice({
    required List<SavedTraining> archiveLocal,
    required Set<String> dropLocalIds,
    required List<SavedTraining> keep,
    Map<String, String?> accountCopies = const <String, String?>{},
  }) async {
    await drop(dropLocalIds);
    for (final SavedTraining training in keep) {
      await save(training);
    }
  }

  @override
  Future<void> beginActive({
    required String id,
    required DateTime startedAt,
    required TrainingKind kind,
    String? cardioMode,
  }) async {
    active = SavedTraining(
      id: id,
      startedAt: startedAt,
      endedAt: startedAt,
      samples: const <HeartRateMeasurement>[],
      kind: kind,
      cardioMode: cardioMode,
    );
  }

  @override
  Future<int> appendActiveSamples(
    String id,
    List<HeartRateMeasurement> samples,
  ) async {
    if (failAppend) {
      throw StateError('disk full');
    }
    final SavedTraining? current = active;
    if (current == null || current.id != id) {
      throw StateError('No active training $id');
    }
    active = SavedTraining(
      id: current.id,
      startedAt: current.startedAt,
      endedAt: current.endedAt,
      samples: samples,
      exerciseReps: current.exerciseReps,
      exerciseWeights: current.exerciseWeights,
      exerciseSetReps: current.exerciseSetReps,
      emomCounts: current.emomCounts,
      exerciseMoves: current.exerciseMoves,
      effortSpans: current.effortSpans,
      kind: current.kind,
      cardioMode: current.cardioMode,
    );
    return samples.length;
  }

  @override
  Future<void> saveActiveDetails(SavedTraining training) async {
    final SavedTraining? current = active;
    if (current == null || current.id != training.id) {
      throw StateError('No active training ${training.id}');
    }
    active = SavedTraining(
      id: current.id,
      startedAt: current.startedAt,
      endedAt: current.endedAt,
      samples: current.samples,
      exerciseReps: training.exerciseReps,
      exerciseWeights: training.exerciseWeights,
      exerciseSetReps: training.exerciseSetReps,
      emomCounts: training.emomCounts,
      exerciseMoves: training.exerciseMoves,
      effortSpans: training.effortSpans,
      kind: training.kind,
      cardioMode: training.cardioMode,
    );
  }

  @override
  Future<SavedTraining?> loadActive() async => active;

  @override
  Future<void> discardActive() async {
    active = null;
  }
}
