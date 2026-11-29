enum HeartRateConnectionStatus { disconnected, connecting, connected }

/// Body Sensor Location values from the Heart Rate Service.
enum HeartRateSensorLocation {
  other,
  chest,
  wrist,
  finger,
  hand,
  earLobe,
  foot,
}

/// A chest strap that advertises the standard Heart Rate Service.
final class HeartRateDevice {
  const HeartRateDevice({
    required this.id,
    required this.name,
    required this.connectionStatus,
    this.signalStrength,
    this.sensorLocation,
  });

  final String id;
  final String name;
  final HeartRateConnectionStatus connectionStatus;

  /// RSSI in dBm when the scan provided it.
  final int? signalStrength;
  final HeartRateSensorLocation? sensorLocation;

  bool get isConnected =>
      connectionStatus == HeartRateConnectionStatus.connected;
}

final class HeartRateLinkEvent {
  const HeartRateLinkEvent({required this.deviceId, required this.status});

  final String deviceId;
  final HeartRateConnectionStatus status;
}
