import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/heart_rate_summary.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// One finished training kept for history and export.
final class SavedTraining {
  const SavedTraining({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.samples,
    this.exerciseReps = const <int?>[],
    this.exerciseWeights = const <String>[],
    this.exerciseSetReps = const <List<int?>>[],
    this.emomCounts = const <int>[],
    this.exerciseMoves = const <String>[],
    this.effortSpans = const <EffortSpan>[],
    this.kind = TrainingKind.gold,
    this.cardioMode,
    this.deletedAt,
    this.serverUpdatedAt,
  });

  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<HeartRateMeasurement> samples;

  /// One repetition count per EMOM exercise, when every minute of that
  /// exercise was the same. A null entry was left blank or the minutes differ.
  /// For a standard, one count per station. For Speed Fit, one number: the
  /// repetitions at each of its three stops.
  final List<int?> exerciseReps;

  /// Weight written for each strength lift, in exercise order.
  /// An empty entry means that lift was left blank.
  final List<String> exerciseWeights;

  /// Repetitions in each set, one row per strength lift.
  /// For EMOM, one row per exercise and one value per minute.
  /// A null entry means that set or minute was left blank.
  final List<List<int?>> exerciseSetReps;

  /// EMOM minutes of each exercise, in the same order as [exerciseReps].
  final List<int> emomCounts;

  /// Standard move name for each EMOM exercise, in the same order.
  final List<String> exerciseMoves;

  /// Work and rest stretches, in the order the timer closed them.
  final List<EffortSpan> effortSpans;
  final TrainingKind kind;

  /// Stored cardio type: `sprint`, `steady`, or `zone2`.
  /// Empty when the session was saved before types were recorded.
  final String? cardioMode;
  final DateTime? deletedAt;

  /// Last server change time. Used for upload conflicts, not shown in the UI.
  final DateTime? serverUpdatedAt;

  bool get isDeleted => deletedAt != null;

  bool get hasExerciseReps => exerciseReps.any((int? reps) => reps != null);

  bool get hasExerciseWeights =>
      exerciseWeights.any((String weight) => weight.trim().isNotEmpty);

  bool get hasExerciseSetReps => exerciseSetReps.any(
    (List<int?> sets) => sets.any((int? reps) => reps != null),
  );

  bool get hasEmomCounts => emomCounts.isNotEmpty;

  bool get hasExerciseMoves => exerciseMoves.isNotEmpty;

  /// Same session, with the numbers written after the workout replaced.
  SavedTraining withLoggedWork({
    List<int?>? exerciseReps,
    List<String>? exerciseWeights,
    List<List<int?>>? exerciseSetReps,
    List<int>? emomCounts,
    List<String>? exerciseMoves,
  }) {
    final sets = exerciseSetReps ?? this.exerciseSetReps;
    return SavedTraining(
      id: id,
      startedAt: startedAt,
      endedAt: endedAt,
      samples: samples,
      exerciseReps: List<int?>.unmodifiable(exerciseReps ?? this.exerciseReps),
      exerciseWeights: List<String>.unmodifiable(
        exerciseWeights ?? this.exerciseWeights,
      ),
      exerciseSetReps: List<List<int?>>.unmodifiable(<List<int?>>[
        for (final row in sets) List<int?>.unmodifiable(row),
      ]),
      emomCounts: List<int>.unmodifiable(emomCounts ?? this.emomCounts),
      exerciseMoves: List<String>.unmodifiable(
        exerciseMoves ?? this.exerciseMoves,
      ),
      effortSpans: effortSpans,
      kind: kind,
      cardioMode: cardioMode,
      deletedAt: deletedAt,
      serverUpdatedAt: serverUpdatedAt,
    );
  }

  SavedTraining markDeleted(DateTime deletedAt) {
    return SavedTraining(
      id: id,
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
      deletedAt: deletedAt,
      serverUpdatedAt: serverUpdatedAt,
    );
  }

  Duration get duration => endedAt.difference(startedAt);

  /// End of the recording. Speed Fit measures one more minute of recovery
  /// after its time stopped.
  DateTime get recordedUntil {
    var until = endedAt;
    for (final EffortSpan span in effortSpans) {
      if (span.endedAt.isAfter(until)) {
        until = span.endedAt;
      }
    }
    return until;
  }

  /// Heart rate until [endedAt], without the recovery measured after it.
  List<HeartRateMeasurement> get trainingSamples {
    if (samples.isEmpty || !samples.last.timestamp.isAfter(endedAt)) {
      return samples;
    }
    return <HeartRateMeasurement>[
      for (final HeartRateMeasurement sample in samples)
        if (!sample.timestamp.isAfter(endedAt)) sample,
    ];
  }

  int? get averageBpm => heartRateSummary(trainingSamples).averageBpm;

  int? get minBpm => heartRateSummary(trainingSamples).minBpm;

  int? get maxBpm => heartRateSummary(trainingSamples).maxBpm;

  factory SavedTraining.recorded({
    required DateTime startedAt,
    required DateTime endedAt,
    required List<HeartRateMeasurement> samples,
    List<int?> exerciseReps = const <int?>[],
    List<String> exerciseWeights = const <String>[],
    List<List<int?>> exerciseSetReps = const <List<int?>>[],
    List<int> emomCounts = const <int>[],
    List<String> exerciseMoves = const <String>[],
    List<EffortSpan> effortSpans = const <EffortSpan>[],
    TrainingKind kind = TrainingKind.gold,
    String? cardioMode,
  }) {
    return SavedTraining(
      id: startedAt.toUtc().millisecondsSinceEpoch.toString(),
      startedAt: startedAt,
      endedAt: endedAt,
      samples: List<HeartRateMeasurement>.unmodifiable(samples),
      exerciseReps: List<int?>.unmodifiable(exerciseReps),
      exerciseWeights: List<String>.unmodifiable(exerciseWeights),
      exerciseSetReps: List<List<int?>>.unmodifiable(<List<int?>>[
        for (final sets in exerciseSetReps) List<int?>.unmodifiable(sets),
      ]),
      emomCounts: List<int>.unmodifiable(emomCounts),
      exerciseMoves: List<String>.unmodifiable(exerciseMoves),
      effortSpans: List<EffortSpan>.unmodifiable(effortSpans),
      kind: kind,
      cardioMode: cardioMode,
    );
  }
}
