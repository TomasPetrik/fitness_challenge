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
    expect(session.chartBpm, <int>[60, 80, 70]);
  });

  test('keeps only the chart window while stats cover every sample', () {
    var session = const HeartRateSession.empty();
    for (var bpm = 1; bpm <= HeartRateSession.chartCapacity + 5; bpm++) {
      session = session.add(sample(bpm));
    }

    expect(session.chartBpm, hasLength(HeartRateSession.chartCapacity));
    expect(session.chartBpm.first, 6);
    expect(session.chartBpm.last, HeartRateSession.chartCapacity + 5);
    expect(session.sampleCount, HeartRateSession.chartCapacity + 5);
    expect(session.minBpm, 1);
    expect(session.maxBpm, HeartRateSession.chartCapacity + 5);
  });
}
