import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';

/// In-memory samples for the current connection.
///
/// The chart keeps a bounded window so a long session cannot grow without
/// limit. Average, minimum, and maximum still cover every sample.
final class HeartRateSession {
  const HeartRateSession({
    required this.chartSamples,
    required this.sampleCount,
    required this.bpmSum,
    this.latest,
    this.minBpm,
    this.maxBpm,
  });

  /// Samples outside this span cannot appear on the chart.
  static const Duration chartSpan = Duration(minutes: 5);

  const HeartRateSession.empty()
    : chartSamples = const <HeartRateMeasurement>[],
      sampleCount = 0,
      bpmSum = 0,
      latest = null,
      minBpm = null,
      maxBpm = null;

  final List<HeartRateMeasurement> chartSamples;
  final int sampleCount;
  final int bpmSum;
  final HeartRateMeasurement? latest;
  final int? minBpm;
  final int? maxBpm;

  double? get averageBpm => sampleCount == 0 ? null : bpmSum / sampleCount;

  HeartRateSession add(HeartRateMeasurement measurement) {
    final cutoff = measurement.timestamp.subtract(chartSpan);
    final kept = <HeartRateMeasurement>[
      for (final sample in chartSamples)
        if (!sample.timestamp.isBefore(cutoff)) sample,
      measurement,
    ];
    return HeartRateSession(
      chartSamples: List<HeartRateMeasurement>.unmodifiable(kept),
      sampleCount: sampleCount + 1,
      bpmSum: bpmSum + measurement.bpm,
      latest: measurement,
      minBpm: minBpm == null || measurement.bpm < minBpm!
          ? measurement.bpm
          : minBpm,
      maxBpm: maxBpm == null || measurement.bpm > maxBpm!
          ? measurement.bpm
          : maxBpm,
    );
  }
}
