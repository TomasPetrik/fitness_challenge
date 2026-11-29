import 'package:fitness_challenge/features/heart_rate_monitor/data/heart_rate_packet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final timestamp = DateTime.utc(2026);

  test('parses an 8-bit heart rate', () {
    final measurement = parseHeartRateMeasurement(<int>[0x00, 60], timestamp);

    expect(measurement?.bpm, 60);
    expect(measurement?.sensorContactDetected, isNull);
    expect(measurement?.energyExpended, isNull);
    expect(measurement?.rrIntervalsMs, isEmpty);
  });

  test('parses a 16-bit heart rate', () {
    final measurement = parseHeartRateMeasurement(<int>[
      0x01,
      0x2C,
      0x01,
    ], timestamp);

    expect(measurement?.bpm, 300);
  });

  test('parses sensor contact only when the strap supports it', () {
    final detected = parseHeartRateMeasurement(<int>[0x06, 80], timestamp);
    final missing = parseHeartRateMeasurement(<int>[0x02, 70], timestamp);
    final unsupported = parseHeartRateMeasurement(<int>[0x00, 65], timestamp);

    expect(detected?.sensorContactDetected, isTrue);
    expect(missing?.sensorContactDetected, isFalse);
    expect(unsupported?.sensorContactDetected, isNull);
  });

  test('parses energy expended and RR intervals in milliseconds', () {
    final measurement = parseHeartRateMeasurement(<int>[
      0x18,
      60,
      0xE8,
      0x03,
      0x00,
      0x04,
      0x00,
      0x02,
    ], timestamp);

    expect(measurement?.bpm, 60);
    expect(measurement?.energyExpended, 1000);
    expect(measurement?.rrIntervalsMs, <int>[1000, 500]);
  });

  test('rejects a packet that is shorter than its flags claim', () {
    expect(parseHeartRateMeasurement(<int>[], timestamp), isNull);
    expect(parseHeartRateMeasurement(<int>[0x01], timestamp), isNull);
    expect(parseHeartRateMeasurement(<int>[0x08, 60], timestamp), isNull);
    expect(parseHeartRateMeasurement(<int>[0x10, 60, 0x01], timestamp), isNull);
  });
}
