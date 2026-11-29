/// One notification from the Heart Rate Measurement characteristic.
final class HeartRateMeasurement {
  const HeartRateMeasurement({
    required this.bpm,
    required this.timestamp,
    this.sensorContactDetected,
    this.energyExpended,
    this.rrIntervalsMs = const <int>[],
  });

  final int bpm;

  /// When the phone received the packet. The profile does not include a clock.
  final DateTime timestamp;

  /// Null when the strap does not report contact.
  final bool? sensorContactDetected;

  /// Kilojoules, when the strap includes the energy field.
  final int? energyExpended;

  /// RR intervals converted to whole milliseconds.
  final List<int> rrIntervalsMs;
}
