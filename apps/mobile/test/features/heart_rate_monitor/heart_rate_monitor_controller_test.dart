import 'package:fitness_challenge/features/heart_rate_monitor/data/last_strap_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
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
        savedStrapsStoreProvider.overrideWithValue(MemorySavedStrapsStore()),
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

    final again = container.read(heartRateMonitorProvider);
    expect(again, isA<HeartRateMonitorLive>());
    expect(repository.connectCount, greaterThan(1));
  });

  test('stays on the session chart and scans again when reconnect fails', () async {
    final notifier = container.read(heartRateMonitorProvider.notifier);
    await notifier.connect('strap-1');
    repository.connectFailure = const DeviceNotFoundFailure();
    repository.link.add(
      const HeartRateLinkEvent(
        deviceId: 'strap-1',
        status: HeartRateConnectionStatus.disconnected,
      ),
    );
    await pumpEventQueue();

    expect(
      container.read(heartRateMonitorProvider),
      isA<HeartRateMonitorReconnecting>(),
    );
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
        savedStrapsStoreProvider.overrideWithValue(MemorySavedStrapsStore()),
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

  test(
    'keeps every connected strap and drops one when it is unpaired',
    () async {
      final straps = MemorySavedStrapsStore();
      final localRepository = FakeHeartRateRepository();
      final local = ProviderContainer(
        overrides: [
          heartRateRepositoryProvider.overrideWithValue(localRepository),
          lastStrapStoreProvider.overrideWithValue(MemoryLastStrapStore('old')),
          savedStrapsStoreProvider.overrideWithValue(straps),
        ],
      );
      addTearDown(() async {
        local.dispose();
        await localRepository.close();
      });
      local.read(heartRateMonitorProvider);
      await pumpEventQueue();
      final notifier = local.read(heartRateMonitorProvider.notifier);

      await notifier.connect('strap-1');
      await notifier.disconnect();
      await notifier.connect('strap-2');

      expect(straps.straps.map((SavedStrap strap) => strap.id), <String>[
        'strap-2',
        'strap-1',
        'old',
      ]);
      expect(straps.straps.first.name, 'Polar H10');

      await notifier.removePairing('strap-1');

      expect(straps.straps.map((SavedStrap strap) => strap.id), <String>[
        'strap-2',
        'old',
      ]);
      expect(localRepository.unpaired, <String>['strap-1']);
    },
  );

  test(
    'shows an unpaired strap again on the next search without connecting it',
    () async {
      final notifier = container.read(heartRateMonitorProvider.notifier);
      notifier.setAutoConnect(false);
      repository.adapter.add(HeartRateAdapterStatus.on);
      await notifier.startScan();
      repository.devices.add(const <HeartRateDevice>[
        HeartRateDevice(
          id: 'strap-1',
          name: 'Polar H10',
          connectionStatus: HeartRateConnectionStatus.disconnected,
        ),
      ]);
      await pumpEventQueue();

      await notifier.removePairing('strap-1');
      notifier.setAutoConnect(true);
      repository.devices.add(const <HeartRateDevice>[
        HeartRateDevice(
          id: 'strap-1',
          name: 'Polar H10',
          connectionStatus: HeartRateConnectionStatus.disconnected,
        ),
      ]);
      await pumpEventQueue();

      final state = container.read(heartRateMonitorProvider);
      expect(state.devices.map((HeartRateDevice device) => device.id), <String>[
        'strap-1',
      ]);
      expect(state, isA<HeartRateMonitorScanning>());
    },
  );

  test(
    'keeps the pulse curve when the strap drops and connects again',
    () async {
      final notifier = container.read(heartRateMonitorProvider.notifier);
      await notifier.connect('strap-1');
      final first = DateTime.utc(2026, 1, 1, 12);
      repository.measurements.add(
        HeartRateMeasurement(bpm: 72, timestamp: first),
      );
      await pumpEventQueue();

      repository.link.add(
        const HeartRateLinkEvent(
          deviceId: 'strap-1',
          status: HeartRateConnectionStatus.disconnected,
        ),
      );
      await pumpEventQueue();

      await notifier.connect('strap-1');
      repository.measurements.add(
        HeartRateMeasurement(
          bpm: 90,
          timestamp: first.add(const Duration(seconds: 1)),
        ),
      );
      await pumpEventQueue();

      final live =
          container.read(heartRateMonitorProvider) as HeartRateMonitorLive;
      expect(live.session.chartSamples.map((sample) => sample.bpm), <int>[
        72,
        90,
      ]);
      expect(live.session.latest?.bpm, 90);
    },
  );

  test('connects again when Bluetooth turns back on', () async {
    final notifier = container.read(heartRateMonitorProvider.notifier);
    await notifier.connect('strap-1');
    final first = DateTime.utc(2026, 1, 1, 12);
    repository.measurements.add(
      HeartRateMeasurement(bpm: 72, timestamp: first),
    );
    await pumpEventQueue();

    final connectsBefore = repository.connectCount;
    repository.adapter.add(HeartRateAdapterStatus.off);
    await pumpEventQueue();
    expect(
      container.read(heartRateMonitorProvider),
      isA<HeartRateMonitorBluetoothOff>(),
    );

    repository.adapter.add(HeartRateAdapterStatus.on);
    await pumpEventQueue();
    expect(repository.connectCount, greaterThan(connectsBefore));

    final live =
        container.read(heartRateMonitorProvider) as HeartRateMonitorLive;
    expect(live.device.id, 'strap-1');
    expect(live.session.latest?.bpm, 72);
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
