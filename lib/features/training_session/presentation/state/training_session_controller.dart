import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final trainingSessionProvider =
    NotifierProvider<TrainingSessionController, TrainingSessionState>(
      TrainingSessionController.new,
    );

class TrainingSessionController extends Notifier<TrainingSessionState> {
  StreamSubscription<HeartRateMeasurement>? _measurements;

  @override
  TrainingSessionState build() {
    ref.onDispose(() {
      unawaited(_measurements?.cancel());
    });
    return const TrainingSessionIdle();
  }

  void start() {
    unawaited(_measurements?.cancel());
    final startedAt = DateTime.now();
    state = TrainingSessionRecording(
      startedAt: startedAt,
      samples: const <HeartRateMeasurement>[],
    );
    _measurements = ref
        .read(heartRateRepositoryProvider)
        .watchMeasurements()
        .listen(_record);
  }

  /// Drops a session that was left unfinished. Nothing is written to history.
  void discard() {
    unawaited(_measurements?.cancel());
    _measurements = null;
    state = const TrainingSessionIdle();
  }

  Future<void> stop({
    int exerciseCount = 0,
    TrainingKind kind = TrainingKind.gold,
    List<int> emomCounts = const <int>[],
    List<String> exerciseMoves = const <String>[],
  }) async {
    final current = state;
    if (current is! TrainingSessionRecording) {
      return;
    }
    await _measurements?.cancel();
    _measurements = null;
    final endedAt = DateTime.now();
    final saved = SavedTraining.recorded(
      startedAt: current.startedAt,
      endedAt: endedAt,
      samples: current.samples,
      emomCounts: emomCounts,
      exerciseMoves: exerciseMoves,
      kind: kind,
    );
    await ref.read(trainingHistoryRepositoryProvider).save(saved);
    ref.invalidate(trainingHistoryProvider);
    state = TrainingSessionFinished(
      startedAt: current.startedAt,
      endedAt: endedAt,
      samples: current.samples,
      exerciseCount: exerciseCount,
      emomCounts: List<int>.unmodifiable(emomCounts),
      exerciseMoves: List<String>.unmodifiable(exerciseMoves),
      kind: kind,
    );
  }

  Future<void> saveExerciseReps(List<int?> exerciseReps) async {
    final current = state;
    if (current is! TrainingSessionFinished) {
      return;
    }
    final saved = SavedTraining.recorded(
      startedAt: current.startedAt,
      endedAt: current.endedAt,
      samples: current.samples,
      exerciseReps: exerciseReps,
      emomCounts: current.emomCounts,
      exerciseMoves: current.exerciseMoves,
      kind: current.kind,
    );
    await ref.read(trainingHistoryRepositoryProvider).save(saved);
    ref.invalidate(trainingHistoryProvider);
  }

  Future<void> saveExerciseWeights(
    List<String> exerciseWeights,
    List<List<int?>> exerciseSetReps,
  ) async {
    final current = state;
    if (current is! TrainingSessionFinished) {
      return;
    }
    final saved = SavedTraining.recorded(
      startedAt: current.startedAt,
      endedAt: current.endedAt,
      samples: current.samples,
      exerciseWeights: exerciseWeights,
      exerciseSetReps: exerciseSetReps,
      kind: current.kind,
    );
    await ref.read(trainingHistoryRepositoryProvider).save(saved);
    ref.invalidate(trainingHistoryProvider);
  }

  void _record(HeartRateMeasurement measurement) {
    final current = state;
    if (current is! TrainingSessionRecording) {
      return;
    }
    state = TrainingSessionRecording(
      startedAt: current.startedAt,
      samples: List<HeartRateMeasurement>.unmodifiable(<HeartRateMeasurement>[
        ...current.samples,
        measurement,
      ]),
    );
  }
}
