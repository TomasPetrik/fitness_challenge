import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// List row for one finished training. Samples and logged work stay unloaded.
final class TrainingSummary {
  const TrainingSummary({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.kind,
    required this.sampleCount,
    this.cardioMode,
    this.averageBpm,
    this.minBpm,
    this.maxBpm,
  });

  factory TrainingSummary.fromSaved(SavedTraining training) {
    return TrainingSummary(
      id: training.id,
      startedAt: training.startedAt,
      endedAt: training.endedAt,
      kind: training.kind,
      cardioMode: training.cardioMode,
      sampleCount: training.samples.length,
      averageBpm: training.averageBpm,
      minBpm: training.minBpm,
      maxBpm: training.maxBpm,
    );
  }

  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final TrainingKind kind;
  final String? cardioMode;
  final int sampleCount;
  final int? averageBpm;
  final int? minBpm;
  final int? maxBpm;

  Duration get duration => endedAt.difference(startedAt);
}

/// Samples and effort spans the history card needs for zones, calories, and
/// the cardio badge. Loaded apart from the summary list query.
final class TrainingCardExtras {
  const TrainingCardExtras({required this.samples, required this.effortSpans});

  final List<HeartRateMeasurement> samples;
  final List<EffortSpan> effortSpans;
}
