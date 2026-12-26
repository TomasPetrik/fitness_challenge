import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

sealed class TrainingSessionState {
  const TrainingSessionState();
}

final class TrainingSessionIdle extends TrainingSessionState {
  const TrainingSessionIdle();
}

final class TrainingSessionRecording extends TrainingSessionState {
  const TrainingSessionRecording({
    required this.startedAt,
    required this.samples,
    this.kind = TrainingKind.gold,
    this.cardioMode,
    this.minimumLength,
  });

  final DateTime startedAt;
  final List<HeartRateMeasurement> samples;
  final TrainingKind kind;
  final String? cardioMode;

  /// Shortest length kept without a question. Null uses the one of [kind].
  final Duration? minimumLength;
}

final class TrainingSessionFinished extends TrainingSessionState {
  const TrainingSessionFinished({
    required this.startedAt,
    required this.endedAt,
    required this.samples,
    this.exerciseCount = 0,
    this.emomCounts = const <int>[],
    this.exerciseMoves = const <String>[],
    this.exerciseReps = const <int?>[],
    this.exerciseWeights = const <String>[],
    this.exerciseSetReps = const <List<int?>>[],
    this.effortSpans = const <EffortSpan>[],
    this.kind = TrainingKind.gold,
    this.cardioMode,
    this.awaitingSaveChoice = false,
    this.minimumLength,
    this.recoveryEndsAt,
  });

  final DateTime startedAt;
  final DateTime endedAt;
  final List<HeartRateMeasurement> samples;

  /// EMOM exercises, or stations of a standard, in the session that just
  /// ended. Zero for other trainings.
  final int exerciseCount;

  /// Minutes of each EMOM exercise, in exercise order.
  final List<int> emomCounts;

  /// Standard move name for each EMOM exercise, in exercise order.
  final List<String> exerciseMoves;

  /// One repetition count per EMOM exercise, when every minute of that
  /// exercise was the same. A null entry was left blank or the minutes differ.
  final List<int?> exerciseReps;

  /// Weight written for each strength lift, in exercise order.
  final List<String> exerciseWeights;

  /// Repetitions in each set, one row per strength lift.
  /// For EMOM, one row per exercise and one value per minute.
  final List<List<int?>> exerciseSetReps;
  final List<EffortSpan> effortSpans;
  final TrainingKind kind;
  final String? cardioMode;

  /// The session is shorter than its minimum and is not in history yet.
  final bool awaitingSaveChoice;

  /// Shortest length kept without a question. Null uses the one of [kind].
  final Duration? minimumLength;

  /// The time is stopped, but the heart rate is still recorded until then.
  final DateTime? recoveryEndsAt;

  Duration get duration => endedAt.difference(startedAt);

  /// The same session after the recovery minute. [rest] is what was measured.
  TrainingSessionFinished recovered(EffortSpan? rest) {
    return copyWith(
      effortSpans: <EffortSpan>[...effortSpans, ?rest],
      endsRecovery: true,
    );
  }

  TrainingSessionFinished copyWith({
    List<HeartRateMeasurement>? samples,
    List<EffortSpan>? effortSpans,
    bool endsRecovery = false,
    List<int?>? exerciseReps,
    List<String>? exerciseWeights,
    List<List<int?>>? exerciseSetReps,
    bool? awaitingSaveChoice,
  }) {
    return TrainingSessionFinished(
      startedAt: startedAt,
      endedAt: endedAt,
      samples: samples ?? this.samples,
      exerciseCount: exerciseCount,
      emomCounts: emomCounts,
      exerciseMoves: exerciseMoves,
      exerciseReps: exerciseReps ?? this.exerciseReps,
      exerciseWeights: exerciseWeights ?? this.exerciseWeights,
      exerciseSetReps: exerciseSetReps ?? this.exerciseSetReps,
      effortSpans: effortSpans ?? this.effortSpans,
      kind: kind,
      cardioMode: cardioMode,
      awaitingSaveChoice: awaitingSaveChoice ?? this.awaitingSaveChoice,
      minimumLength: minimumLength,
      recoveryEndsAt: endsRecovery ? null : recoveryEndsAt,
    );
  }

  SavedTraining toSaved() {
    return SavedTraining.recorded(
      startedAt: startedAt,
      endedAt: endedAt,
      samples: samples,
      exerciseReps: exerciseReps,
      exerciseWeights: exerciseWeights,
      exerciseSetReps: exerciseSetReps,
      emomCounts: emomCounts,
      exerciseMoves: exerciseMoves,
      effortSpans: effortSpans,
      kind: kind,
      cardioMode: cardioMode,
    );
  }
}
