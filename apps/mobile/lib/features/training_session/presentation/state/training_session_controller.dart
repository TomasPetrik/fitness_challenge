import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/emom_reps.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_session/domain/short_training.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How often unsaved heart-rate samples are written during a live session.
const Duration liveSampleFlushInterval = Duration(seconds: 5);

final trainingSessionProvider =
    NotifierProvider<TrainingSessionController, TrainingSessionState>(
      TrainingSessionController.new,
    );

class TrainingSessionController extends Notifier<TrainingSessionState> {
  StreamSubscription<HeartRateMeasurement>? _measurements;
  Timer? _flushTimer;
  Timer? _recoveryTimer;
  Future<void>? _beginActive;
  var _activeReady = false;
  var _flushing = false;
  var _liveWorkKey = '';

  @override
  TrainingSessionState build() {
    ref.onDispose(() {
      _flushTimer?.cancel();
      _recoveryTimer?.cancel();
      unawaited(_measurements?.cancel());
    });
    return const TrainingSessionIdle();
  }

  void start({
    DateTime? startedAt,
    TrainingKind kind = TrainingKind.gold,
    String? cardioMode,
    Duration? minimumLength,
  }) {
    if (state is! TrainingSessionIdle) {
      discard();
    }
    final DateTime started = startedAt ?? DateTime.now();
    state = TrainingSessionRecording(
      startedAt: started,
      samples: const <HeartRateMeasurement>[],
      kind: kind,
      cardioMode: cardioMode,
      minimumLength: minimumLength,
    );
    _activeReady = false;
    _liveWorkKey = '';
    _measurements = ref
        .read(heartRateRepositoryProvider)
        .watchMeasurements()
        .listen(_record);
    _beginActive = _openActive();
    unawaited(_beginActive!.then((_) => flushLive()));
    _flushTimer?.cancel();
    _flushTimer = Timer.periodic(liveSampleFlushInterval, (_) {
      unawaited(flushLive());
    });
  }

  /// Writes unsaved samples. A failure leaves them in memory for the next try.
  Future<void> flushLive() async {
    if (_flushing) {
      return;
    }
    final TrainingSessionState current = state;
    if (current is! TrainingSessionRecording) {
      return;
    }
    _flushing = true;
    try {
      await _ensureActive(current);
      if (!_activeReady) {
        return;
      }
      await ref
          .read(localTrainingHistoryRepositoryProvider)
          .appendActiveSamples(_clientId(current.startedAt), current.samples);
    } on Object {
      // The timer and the strap keep running. The next flush retries.
    } finally {
      _flushing = false;
    }
  }

  /// Stores closed stretches and logged work as soon as they change.
  Future<void> noteLiveWork({
    required List<EffortSpan> effortSpans,
    List<int> emomCounts = const <int>[],
    List<String> exerciseMoves = const <String>[],
    List<List<int?>> exerciseSetReps = const <List<int?>>[],
    bool force = false,
  }) async {
    final TrainingSessionState current = state;
    if (current is! TrainingSessionRecording) {
      return;
    }
    final String key =
        '${effortSpans.length}|$emomCounts|$exerciseMoves|$exerciseSetReps';
    if (!force && key == _liveWorkKey) {
      return;
    }
    _liveWorkKey = key;
    try {
      await _ensureActive(current);
      if (!_activeReady) {
        return;
      }
      await ref
          .read(localTrainingHistoryRepositoryProvider)
          .saveActiveDetails(
            SavedTraining(
              id: _clientId(current.startedAt),
              startedAt: current.startedAt,
              endedAt: current.startedAt,
              samples: current.samples,
              emomCounts: emomCounts,
              exerciseMoves: exerciseMoves,
              exerciseSetReps: exerciseSetReps,
              effortSpans: effortSpans,
              kind: current.kind,
              cardioMode: current.cardioMode,
            ),
          );
    } on Object {
      _liveWorkKey = '';
    }
  }

  /// Drops a session that was left unfinished. Nothing is written to history.
  ///
  /// An idle controller leaves a stored active row alone so a restart can
  /// still offer that unfinished training.
  void discard() {
    final TrainingSessionState current = state;
    final bool dropStored =
        current is TrainingSessionRecording ||
        current is TrainingSessionFinished;
    _flushTimer?.cancel();
    _flushTimer = null;
    _recoveryTimer?.cancel();
    _recoveryTimer = null;
    unawaited(_measurements?.cancel());
    _measurements = null;
    _beginActive = null;
    _activeReady = false;
    _liveWorkKey = '';
    state = const TrainingSessionIdle();
    if (dropStored) {
      unawaited(_discardActive());
    }
  }

  /// Ends the recording. With [recovery] the session is saved right away and
  /// the heart rate goes on being recorded for that long, when a strap sends it.
  Future<void> stop({
    int exerciseCount = 0,
    TrainingKind? kind,
    List<int?> exerciseReps = const <int?>[],
    Duration? recovery,
    List<int> emomCounts = const <int>[],
    List<String> exerciseMoves = const <String>[],
    List<List<int?>> exerciseSetReps = const <List<int?>>[],
    List<EffortSpan> effortSpans = const <EffortSpan>[],
    String? cardioMode,
    bool persist = true,
  }) async {
    final TrainingSessionState started = state;
    if (started is! TrainingSessionRecording) {
      return;
    }
    final DateTime endedAt = DateTime.now();
    _flushTimer?.cancel();
    _flushTimer = null;
    final bool recovers = recovery != null && _hasPulse(started, endedAt);
    if (!recovers) {
      unawaited(_measurements?.cancel());
      _measurements = null;
    }
    await flushLive();
    await noteLiveWork(
      effortSpans: effortSpans,
      emomCounts: emomCounts,
      exerciseMoves: exerciseMoves,
      exerciseSetReps: exerciseSetReps,
      force: true,
    );
    final TrainingSessionState current = state;
    if (current is! TrainingSessionRecording) {
      return;
    }
    final TrainingKind savedKind = kind ?? current.kind;
    final String? savedMode = cardioMode ?? current.cardioMode;
    final ask =
        persist &&
        trainingNeedsSaveChoice(
          endedAt.difference(current.startedAt),
          kind: savedKind,
          minimum: current.minimumLength,
        );
    state = TrainingSessionFinished(
      startedAt: current.startedAt,
      endedAt: endedAt,
      samples: current.samples,
      exerciseCount: exerciseCount,
      exerciseReps: List<int?>.unmodifiable(exerciseReps),
      emomCounts: List<int>.unmodifiable(emomCounts),
      exerciseMoves: List<String>.unmodifiable(exerciseMoves),
      exerciseSetReps: List<List<int?>>.unmodifiable(<List<int?>>[
        for (final sets in exerciseSetReps) List<int?>.unmodifiable(sets),
      ]),
      effortSpans: List<EffortSpan>.unmodifiable(effortSpans),
      kind: savedKind,
      cardioMode: savedMode,
      awaitingSaveChoice: ask,
      minimumLength: current.minimumLength,
      recoveryEndsAt: recovers ? endedAt.add(recovery) : null,
    );
    if (recovers) {
      _recoveryTimer?.cancel();
      _recoveryTimer = Timer(recovery, () => unawaited(finishRecovery()));
    }
    if (persist && !ask) {
      await persistFinished();
    }
  }

  /// Closes the recovery minute, at its end or sooner when it is skipped, and
  /// adds it to the saved session.
  Future<void> finishRecovery() async {
    final TrainingSessionState current = state;
    if (current is! TrainingSessionFinished || current.recoveryEndsAt == null) {
      return;
    }
    _recoveryTimer?.cancel();
    _recoveryTimer = null;
    unawaited(_measurements?.cancel());
    _measurements = null;
    final DateTime now = DateTime.now();
    final DateTime planned = current.recoveryEndsAt!;
    final DateTime until = now.isBefore(planned) ? now : planned;
    final TrainingSessionFinished next = current.recovered(
      until.isAfter(current.endedAt)
          ? EffortSpan(
              phase: EffortPhase.rest,
              exercise: 0,
              round: 0,
              startedAt: current.endedAt,
              endedAt: until,
              prescribedSeconds: planned.difference(current.endedAt).inSeconds,
            )
          : null,
    );
    state = next;
    if (!next.awaitingSaveChoice) {
      await ref.read(trainingHistoryRepositoryProvider).save(next.toSaved());
      ref.invalidate(trainingHistoryProvider);
      ref.invalidate(trainingHistoryCardExtrasProvider);
    }
  }

  /// A beat arrived in the last seconds, so the strap is on.
  bool _hasPulse(TrainingSessionRecording session, DateTime now) {
    return session.samples.isNotEmpty &&
        now.difference(session.samples.last.timestamp) <=
            const Duration(seconds: 10);
  }

  /// Writes the finished session.
  ///
  /// A training shorter than its minimum stays unsaved until the athlete
  /// chooses to keep it, and this is called only after that choice.
  Future<void> persistFinished() async {
    final current = state;
    if (current is! TrainingSessionFinished) {
      return;
    }
    await ref.read(trainingHistoryRepositoryProvider).save(current.toSaved());
    _activeReady = false;
    // The recovery minute may have added beats while this was being written.
    final TrainingSessionState latest = state;
    if (latest is TrainingSessionFinished && latest.awaitingSaveChoice) {
      state = latest.copyWith(awaitingSaveChoice: false);
    }
    ref.invalidate(trainingHistoryProvider);
    ref.invalidate(trainingHistorySummariesProvider);
    ref.invalidate(trainingHistoryCardExtrasProvider);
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

  /// One count per station of a standard.
  Future<void> saveStationReps(List<int?> repetitions) async {
    final current = state;
    if (current is! TrainingSessionFinished) {
      return;
    }
    final next = current.copyWith(exerciseReps: repetitions);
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
    if (current is TrainingSessionFinished && current.recoveryEndsAt != null) {
      state = current.copyWith(
        samples: List<HeartRateMeasurement>.unmodifiable(<HeartRateMeasurement>[
          ...current.samples,
          measurement,
        ]),
      );
      return;
    }
    if (current is! TrainingSessionRecording) {
      return;
    }
    state = TrainingSessionRecording(
      startedAt: current.startedAt,
      samples: List<HeartRateMeasurement>.unmodifiable(<HeartRateMeasurement>[
        ...current.samples,
        measurement,
      ]),
      kind: current.kind,
      cardioMode: current.cardioMode,
      minimumLength: current.minimumLength,
    );
  }

  Future<void> _openActive() async {
    final TrainingSessionState current = state;
    if (current is! TrainingSessionRecording) {
      return;
    }
    try {
      await ref
          .read(localTrainingHistoryRepositoryProvider)
          .beginActive(
            id: _clientId(current.startedAt),
            startedAt: current.startedAt,
            kind: current.kind,
            cardioMode: current.cardioMode,
          );
      _activeReady = true;
    } on Object {
      _activeReady = false;
    }
  }

  Future<void> _ensureActive(TrainingSessionRecording current) async {
    final Future<void>? pending = _beginActive;
    if (pending != null) {
      await pending;
    }
    if (_activeReady) {
      return;
    }
    _beginActive = _openActive();
    await _beginActive;
  }

  Future<void> _discardActive() async {
    try {
      await ref.read(localTrainingHistoryRepositoryProvider).discardActive();
    } on Object {
      // A leftover active row is offered again on the next start.
    }
  }

  String _clientId(DateTime startedAt) {
    return startedAt.toUtc().millisecondsSinceEpoch.toString();
  }
}
