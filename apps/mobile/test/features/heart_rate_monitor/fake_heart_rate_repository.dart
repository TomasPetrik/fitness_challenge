import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_repository.dart';

final class FakeHeartRateRepository implements HeartRateRepository {
  final StreamController<HeartRateAdapterStatus> adapter =
      StreamController<HeartRateAdapterStatus>.broadcast();
  final StreamController<bool> scanning = StreamController<bool>.broadcast();
  final StreamController<List<HeartRateDevice>> devices =
      StreamController<List<HeartRateDevice>>.broadcast();
  final StreamController<HeartRateMeasurement> measurements =
      StreamController<HeartRateMeasurement>.broadcast();
  final StreamController<HeartRateLinkEvent> link =
      StreamController<HeartRateLinkEvent>.broadcast();

  HeartRateFailure? scanFailure;
  HeartRateFailure? connectFailure;
  int startScanCount = 0;
  int connectCount = 0;
  final List<String> connected = <String>[];
  final List<String> unpaired = <String>[];

  @override
  Stream<HeartRateAdapterStatus> watchAdapterStatus() => adapter.stream;

  @override
  Stream<bool> watchScanning() => scanning.stream;

  @override
  Stream<List<HeartRateDevice>> watchDiscoveredDevices() => devices.stream;

  @override
  Stream<HeartRateMeasurement> watchMeasurements() => measurements.stream;

  @override
  Stream<HeartRateLinkEvent> watchLink() => link.stream;

  @override
  Future<void> startScan() async {
    startScanCount += 1;
    final failure = scanFailure;
    if (failure != null) {
      throw failure;
    }
    scanning.add(true);
  }

  @override
  Future<void> stopScan() async {
    scanning.add(false);
  }

  @override
  Future<HeartRateDevice> connect(String deviceId) async {
    connectCount += 1;
    final failure = connectFailure;
    if (failure != null) {
      throw failure;
    }
    connected.add(deviceId);
    final device = HeartRateDevice(
      id: deviceId,
      name: 'Polar H10',
      connectionStatus: HeartRateConnectionStatus.connected,
      sensorLocation: HeartRateSensorLocation.chest,
    );
    link.add(
      HeartRateLinkEvent(
        deviceId: deviceId,
        status: HeartRateConnectionStatus.connected,
      ),
    );
    return device;
  }

  @override
  Future<void> unpair(String deviceId) async {
    unpaired.add(deviceId);
  }

  @override
  Future<void> disconnect() async {
    link.add(
      const HeartRateLinkEvent(
        deviceId: 'strap',
        status: HeartRateConnectionStatus.disconnected,
      ),
    );
  }

  @override
  void dispose() {}

  Future<void> close() async {
    await adapter.close();
    await scanning.close();
    await devices.close();
    await measurements.close();
    await link.close();
  }
}
