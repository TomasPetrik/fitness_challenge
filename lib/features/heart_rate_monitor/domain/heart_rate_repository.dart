import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';

/// One connected chest strap at a time.
abstract interface class HeartRateRepository {
  Stream<HeartRateAdapterStatus> watchAdapterStatus();

  Stream<bool> watchScanning();

  Stream<List<HeartRateDevice>> watchDiscoveredDevices();

  Stream<HeartRateMeasurement> watchMeasurements();

  Stream<HeartRateLinkEvent> watchLink();

  Future<void> startScan();

  Future<void> stopScan();

  Future<HeartRateDevice> connect(String deviceId);

  Future<void> disconnect();

  Future<void> unpair(String deviceId);

  void dispose();
}
