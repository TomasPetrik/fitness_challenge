import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';

/// Heart-rate totals for one training. The average uses the same rounding
/// the history screens already show.
final class HeartRateSummary {
  const HeartRateSummary({
    required this.sampleCount,
    this.averageBpm,
    this.minBpm,
    this.maxBpm,
  });

  final int sampleCount;
  final int? averageBpm;
  final int? minBpm;
  final int? maxBpm;
}

/// Computes the stored heart-rate summary from the samples of one training.
HeartRateSummary heartRateSummary(List<HeartRateMeasurement> samples) {
  if (samples.isEmpty) {
    return const HeartRateSummary(sampleCount: 0);
  }
  var sum = 0;
  var minBpm = samples.first.bpm;
  var maxBpm = samples.first.bpm;
  for (final HeartRateMeasurement sample in samples) {
    sum += sample.bpm;
    if (sample.bpm < minBpm) {
      minBpm = sample.bpm;
    }
    if (sample.bpm > maxBpm) {
      maxBpm = sample.bpm;
    }
  }
  return HeartRateSummary(
    sampleCount: samples.length,
    averageBpm: (sum / samples.length).round(),
    minBpm: minBpm,
    maxBpm: maxBpm,
  );
}
