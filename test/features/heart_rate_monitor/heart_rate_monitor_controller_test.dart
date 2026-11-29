import 'package:fitness_challenge/features/heart_rate_monitor/data/last_strap_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_heart_rate_repository.dart';

void main() {
  late FakeHeartRateRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeHeartRateRepository();
    container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        lastStrapStoreProvider.overrideWithValue(MemoryLastStrapStore()),
      ],
    );
    container.read(heartRateMonitorProvider);
  });

  tearDown(() async {
    container.dispose();
    await repository.close();
  });

  test('reports Bluetooth off', () async {
    repository.adapter.add(HeartRateAdapterStatus.off);
    await pumpEventQueue();

    expect(
      container.read(heartRateMonitorProvider),
      isA<HeartRateMonitorBluetoothOff>(),
    );
  });

  test('moves to scanning and keeps discovered straps', () async {
    repository.adapter.add(HeartRateAdapterStatus.on);
    await container.read(heartRateMonitorProvider.notifier).startScan();
    repository.devices.add(<HeartRateDevice>[
      const HeartRateDevice(
        id: 'strap-1',
        name: 'Polar H10',
        connectionStatus: HeartRateConnectionStatus.disconnected,
      ),
      const HeartRateDevice(
        id: 'strap-2',
        name: 'Wahoo TICKR',
        connectionStatus: HeartRateConnectionStatus.disconnected,
      ),
    ]);
    await pumpEventQueue();

    final state = container.read(heartRateMonitorProvider);
    expect(state, isA<HeartRateMonitorScanning>());
    expect(state.devices.first.name, 'Polar H10');
  });

  test('shows permission denied when the scan is rejected', () async {
    repository.scanFailure = const PermissionDeniedFailure();

    await container.read(heartRateMonitorProvider.notifier).startScan();

    expect(
      container.read(heartRateMonitorProvider),
      isA<HeartRateMonitorPermissionDenied>(),
    );
  });

  test('shows the live heart rate and then an unexpected disconnect', () async {
    final notifier = container.read(heartRateMonitorProvider.notifier);
    await notifier.connect('strap-1');
    repository.measurements.add(
      HeartRateMeasurement(bpm: 72, timestamp: DateTime.utc(2026)),
    );
    await pumpEventQueue();

    final live = container.read(heartRateMonitorProvider);
    expect(live, isA<HeartRateMonitorLive>());
    expect((live as HeartRateMonitorLive).session.latest?.bpm, 72);

    repository.link.add(
      const HeartRateLinkEvent(
        deviceId: 'strap-1',
        status: HeartRateConnectionStatus.disconnected,
      ),
    );
    await pumpEventQueue();

    final failed = container.read(heartRateMonitorProvider);
    expect(failed, isA<HeartRateMonitorScanning>());
    expect(repository.startScanCount, greaterThan(0));
  });

  test('connects a remembered strap without opening the scan page', () async {
    final localRepository = FakeHeartRateRepository();
    final local = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(localRepository),
        lastStrapStoreProvider.overrideWithValue(
          MemoryLastStrapStore('strap-1'),
        ),
      ],
    );
    addTearDown(() async {
      local.dispose();
      await localRepository.close();
    });
    local.read(heartRateMonitorProvider);
    localRepository.adapter.add(HeartRateAdapterStatus.on);
    await pumpEventQueue();
    localRepository.devices.add(<HeartRateDevice>[
      const HeartRateDevice(
        id: 'strap-1',
        name: 'Polar H10',
        connectionStatus: HeartRateConnectionStatus.disconnected,
      ),
    ]);
    await pumpEventQueue();

    expect(local.read(heartRateMonitorProvider), isA<HeartRateMonitorLive>());
  });

  test('returns to ready when the user disconnects', () async {
    final notifier = container.read(heartRateMonitorProvider.notifier);
    await notifier.connect('strap-1');

    await notifier.disconnect();

    expect(
      container.read(heartRateMonitorProvider),
      isA<HeartRateMonitorReady>(),
    );
  });
}
