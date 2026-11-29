import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';

/// In-memory samples for the current connection.
///
/// The chart keeps a bounded window so a long session cannot grow without
/// limit. Average, minimum, and maximum still cover every sample.
final class HeartRateSession {
  const HeartRateSession({
    required this.chartBpm,
    required this.sampleCount,
    required this.bpmSum,
    this.latest,
    this.minBpm,
    this.maxBpm,
  });

  static const int chartCapacity = 180;

  const HeartRateSession.empty()
    : chartBpm = const <int>[],
      sampleCount = 0,
      bpmSum = 0,
      latest = null,
      minBpm = null,
      maxBpm = null;

  final List<int> chartBpm;
  final int sampleCount;
  final int bpmSum;
  final HeartRateMeasurement? latest;
  final int? minBpm;
  final int? maxBpm;

  double? get averageBpm => sampleCount == 0 ? null : bpmSum / sampleCount;

  HeartRateSession add(HeartRateMeasurement measurement) {
    final nextChart = <int>[...chartBpm, measurement.bpm];
    final window = nextChart.length > chartCapacity
        ? nextChart.sublist(nextChart.length - chartCapacity)
        : nextChart;
    return HeartRateSession(
      chartBpm: List<int>.unmodifiable(window),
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
