import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  HeartRateMeasurement sample(int bpm) {
    return HeartRateMeasurement(bpm: bpm, timestamp: DateTime.utc(2026));
  }

  test('tracks average, minimum, and maximum across the connection', () {
    final session = const HeartRateSession.empty()
        .add(sample(60))
        .add(sample(80))
        .add(sample(70));

    expect(session.averageBpm, 70);
    expect(session.minBpm, 60);
    expect(session.maxBpm, 80);
    expect(session.latest?.bpm, 70);
    expect(session.chartSamples.map((sample) => sample.bpm), <int>[60, 80, 70]);
  });

  test('keeps chart samples from the last five minutes only', () {
    final start = DateTime.utc(2026, 6, 1, 8);
    var session = const HeartRateSession.empty();
    session = session.add(HeartRateMeasurement(bpm: 100, timestamp: start));
    session = session.add(
      HeartRateMeasurement(
        bpm: 140,
        timestamp: start.add(const Duration(minutes: 6)),
      ),
    );

    expect(session.sampleCount, 2);
    expect(session.chartSamples.map((sample) => sample.bpm), <int>[140]);
    expect(session.minBpm, 100);
    expect(session.maxBpm, 140);
  });
}
