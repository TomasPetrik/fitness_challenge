import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/data/heart_rate_data_source.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/heart_rate_repository_impl.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ignores a second scan while one is running', () async {
    final source = _FakeSource();
    final repository = HeartRateRepositoryImpl(source);
    addTearDown(repository.dispose);

    await repository.startScan();
    await repository.startScan();

    expect(source.startCount, 1);
  });

  test('allows another scan after the previous one stops', () async {
    final source = _FakeSource();
    final repository = HeartRateRepositoryImpl(source);
    addTearDown(repository.dispose);

    await repository.startScan();
    source.scanning.add(false);
    await pumpEventQueue();
    await repository.startScan();

    expect(source.startCount, 2);
  });

  test('disconnects the current strap before connecting another', () async {
    final source = _FakeSource();
    final repository = HeartRateRepositoryImpl(source);
    addTearDown(repository.dispose);

    await repository.connect('a');
    await repository.connect('b');

    expect(source.connectedIds, <String>['a', 'b']);
    expect(source.disconnectCount, 1);
  });

  test('refreshes the link when that strap is already connected', () async {
    final source = _FakeSource();
    final repository = HeartRateRepositoryImpl(source);
    addTearDown(repository.dispose);

    await repository.connect('a');
    await repository.connect('a');

    expect(source.connectedIds, <String>['a', 'a']);
    expect(source.disconnectCount, 0);
  });

  test('propagates a scan failure and allows a retry', () async {
    final source = _FakeSource()..scanFailure = const PermissionDeniedFailure();
    final repository = HeartRateRepositoryImpl(source);
    addTearDown(repository.dispose);

    await expectLater(
      repository.startScan(),
      throwsA(isA<PermissionDeniedFailure>()),
    );
    source.scanFailure = null;
    await repository.startScan();

    expect(source.startCount, 2);
  });
}

final class _FakeSource implements HeartRateDataSource {
  final StreamController<bool> scanning = StreamController<bool>.broadcast();
  final List<String> connectedIds = <String>[];
  int startCount = 0;
  int disconnectCount = 0;
  HeartRateFailure? scanFailure;

  @override
  Stream<HeartRateAdapterStatus> watchAdapterStatus() {
    return const Stream<HeartRateAdapterStatus>.empty();
  }

  @override
  Stream<bool> watchScanning() => scanning.stream;

  @override
  Stream<List<HeartRateDevice>> watchDiscoveredDevices() {
    return const Stream<List<HeartRateDevice>>.empty();
  }

  @override
  Stream<HeartRateMeasurement> watchMeasurements() {
    return const Stream<HeartRateMeasurement>.empty();
  }

  @override
  Stream<HeartRateLinkEvent> watchLink() {
    return const Stream<HeartRateLinkEvent>.empty();
  }

  @override
  Future<void> startScan() async {
    startCount += 1;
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
    connectedIds.add(deviceId);
    return HeartRateDevice(
      id: deviceId,
      name: 'Strap',
      connectionStatus: HeartRateConnectionStatus.connected,
    );
  }

  @override
  Future<void> disconnect() async {
    disconnectCount += 1;
  }

  @override
  Future<void> unpair(String deviceId) async {}

  @override
  Future<void> dispose() async {}
}
