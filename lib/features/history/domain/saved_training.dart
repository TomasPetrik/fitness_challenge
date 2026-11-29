import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';

/// One finished training kept for history and export.
final class SavedTraining {
  const SavedTraining({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.samples,
    this.deletedAt,
  });

  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final List<HeartRateMeasurement> samples;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  SavedTraining markDeleted(DateTime deletedAt) {
    return SavedTraining(
      id: id,
      startedAt: startedAt,
      endedAt: endedAt,
      samples: samples,
      deletedAt: deletedAt,
    );
  }

  Duration get duration => endedAt.difference(startedAt);

  int? get averageBpm {
    if (samples.isEmpty) {
      return null;
    }
    final sum = samples.fold<int>(
      0,
      (int total, HeartRateMeasurement sample) => total + sample.bpm,
    );
    return (sum / samples.length).round();
  }

  int? get maxBpm {
    if (samples.isEmpty) {
      return null;
    }
    return samples
        .map((HeartRateMeasurement sample) => sample.bpm)
        .reduce((int a, int b) => a > b ? a : b);
  }

  factory SavedTraining.recorded({
    required DateTime startedAt,
    required DateTime endedAt,
    required List<HeartRateMeasurement> samples,
  }) {
    return SavedTraining(
      id: startedAt.toUtc().millisecondsSinceEpoch.toString(),
      startedAt: startedAt,
      endedAt: endedAt,
      samples: List<HeartRateMeasurement>.unmodifiable(samples),
    );
  }
}
