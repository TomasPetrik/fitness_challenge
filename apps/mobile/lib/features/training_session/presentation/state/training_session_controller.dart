import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/emom_reps.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_session/domain/short_training.dart';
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

  void start({DateTime? startedAt}) {
    if (state is! TrainingSessionIdle) {
      discard();
    }
    final started = startedAt ?? DateTime.now();
    state = TrainingSessionRecording(
      startedAt: started,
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
    List<List<int?>> exerciseSetReps = const <List<int?>>[],
    List<EffortSpan> effortSpans = const <EffortSpan>[],
    String? cardioMode,
    bool persist = true,
  }) async {
    final current = state;
    if (current is! TrainingSessionRecording) {
      return;
    }
    final endedAt = DateTime.now();
    final ask =
        persist &&
        trainingNeedsSaveChoice(
          endedAt.difference(current.startedAt),
          kind: kind,
        );
    final subscription = _measurements;
    _measurements = null;
    state = TrainingSessionFinished(
      startedAt: current.startedAt,
      endedAt: endedAt,
      samples: current.samples,
      exerciseCount: exerciseCount,
      emomCounts: List<int>.unmodifiable(emomCounts),
      exerciseMoves: List<String>.unmodifiable(exerciseMoves),
      exerciseSetReps: List<List<int?>>.unmodifiable(<List<int?>>[
        for (final sets in exerciseSetReps) List<int?>.unmodifiable(sets),
      ]),
      effortSpans: List<EffortSpan>.unmodifiable(effortSpans),
      kind: kind,
      cardioMode: cardioMode,
      awaitingSaveChoice: ask,
    );
    unawaited(subscription?.cancel());
    if (persist && !ask) {
      await persistFinished();
    }
  }

  /// Writes the finished session.
  ///
  /// A training shorter than two minutes stays unsaved until the athlete
  /// chooses to keep it, and this is called only after that choice.
  Future<void> persistFinished() async {
    final current = state;
    if (current is! TrainingSessionFinished) {
      return;
    }
    await ref.read(trainingHistoryRepositoryProvider).save(current.toSaved());
    if (current.awaitingSaveChoice) {
      state = current.copyWith(awaitingSaveChoice: false);
    }
    ref.invalidate(trainingHistoryProvider);
  }

  Future<void> saveExerciseReps(List<List<int?>> minutes) async {
    final current = state;
    if (current is! TrainingSessionFinished) {
      return;
    }
    final next = current.copyWith(
      exerciseSetReps: minutes,
      exerciseReps: sharedEmomReps(minutes),
    );
    state = next;
    await ref.read(trainingHistoryRepositoryProvider).save(next.toSaved());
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
    final next = current.copyWith(
      exerciseWeights: exerciseWeights,
      exerciseSetReps: exerciseSetReps,
    );
    state = next;
    await ref.read(trainingHistoryRepositoryProvider).save(next.toSaved());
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
