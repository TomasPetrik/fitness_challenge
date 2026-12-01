import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_chart_window.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Tanaka maximum is the top of zone 5', () {
    final scale = HeartRateZoneScale.fromProfile(
      const HeartRateProfile(ageYears: 40),
    );

    expect(referenceMaxBpm(40), 180);
    expect(scale.maxBpm, 180);
    expect(scale.zones.last.upperBpm, 180);
    expect(scale.zone1.lowerBpm, 90);
    expect(scale.zoneFor(89), isNull);
    expect(scale.zoneFor(90)?.number, 1);
    expect(scale.zoneFor(180)?.number, 5);
  });

  test('resting heart rate moves the lower edges and keeps the maximum', () {
    final scale = HeartRateZoneScale.fromProfile(
      const HeartRateProfile(ageYears: 40, restingBpm: 60),
    );

    expect(scale.maxBpm, 180);
    expect(scale.zones.last.upperBpm, 180);
    expect(scale.zone1.lowerBpm, 120);
    expect(scale.zoneFor(119), isNull);
  });

  test('women use the Gulati maximum', () {
    final scale = HeartRateZoneScale.fromProfile(
      const HeartRateProfile(ageYears: 40, sex: Sex.female),
    );

    expect(referenceMaxBpm(40, sex: Sex.female), 171);
    expect(referenceMaxBpm(40), 180);
    expect(scale.maxBpm, 171);
    expect(scale.zones.last.upperBpm, 171);
  });

  test('the trace fills a five minute axis, then jumps back to 75 percent', () {
    final startedAt = DateTime.utc(2026, 6, 1, 8);
    final filling = HeartRateChartWindow.resolve(
      startedAt: startedAt,
      now: startedAt.add(const Duration(minutes: 2)),
    );
    expect(filling.start, startedAt);
    expect(filling.end, startedAt.add(HeartRateChartWindow.span));
    expect(
      filling.fraction(startedAt.add(const Duration(minutes: 2))),
      closeTo(0.4, 0.001),
    );

    final full = HeartRateChartWindow.resolve(
      startedAt: startedAt,
      now: startedAt.add(const Duration(minutes: 5)),
    );
    expect(
      full.fraction(startedAt.add(const Duration(minutes: 5))),
      closeTo(0.75, 0.001),
    );

    final later = startedAt.add(const Duration(minutes: 6, seconds: 15));
    final shifted = HeartRateChartWindow.resolve(
      startedAt: startedAt,
      now: later,
    );
    expect(shifted.fraction(later), closeTo(0.75, 0.001));
  });
}
