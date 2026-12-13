import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';

/// Parses a Heart Rate Measurement packet (UUID 2A37).
///
/// Flags in the first byte:
/// bit 0 selects uint8 or uint16 heart rate, bits 1–2 are sensor contact,
/// bit 3 is energy expended, bit 4 is RR intervals. RR values are
/// 1/1024 second and are stored here as whole milliseconds.
///
/// Returns null when the buffer is shorter than the flags claim. One bad
/// notification must not end the session.
HeartRateMeasurement? parseHeartRateMeasurement(
  List<int> bytes,
  DateTime timestamp,
) {
  if (bytes.isEmpty) {
    return null;
  }

  final flags = bytes[0];
  final isUint16 = flags & 0x01 != 0;
  final contactSupported = flags & 0x02 != 0;
  final contactDetected = flags & 0x04 != 0;
  final hasEnergy = flags & 0x08 != 0;
  final hasRr = flags & 0x10 != 0;

  var offset = 1;
  final int bpm;
  if (isUint16) {
    if (bytes.length < offset + 2) {
      return null;
    }
    bpm = bytes[offset] | (bytes[offset + 1] << 8);
    offset += 2;
  } else {
    if (bytes.length < offset + 1) {
      return null;
    }
    bpm = bytes[offset];
    offset += 1;
  }

  int? energyExpended;
  if (hasEnergy) {
    if (bytes.length < offset + 2) {
      return null;
    }
    energyExpended = bytes[offset] | (bytes[offset + 1] << 8);
    offset += 2;
  }

  final rrIntervalsMs = <int>[];
  if (hasRr) {
    if ((bytes.length - offset).isOdd) {
      return null;
    }
    while (offset + 1 < bytes.length) {
      final units = bytes[offset] | (bytes[offset + 1] << 8);
      rrIntervalsMs.add((units * 1000) ~/ 1024);
      offset += 2;
    }
  }

  return HeartRateMeasurement(
    bpm: bpm,
    timestamp: timestamp,
    sensorContactDetected: contactSupported ? contactDetected : null,
    energyExpended: energyExpended,
    rrIntervalsMs: List<int>.unmodifiable(rrIntervalsMs),
  );
}
