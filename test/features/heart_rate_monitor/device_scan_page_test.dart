import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/last_strap_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/device_scan_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_heart_rate_repository.dart';

void main() {
  testWidgets('a scan shows the radar, then the saved strap and the rest', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = FakeHeartRateRepository();
    addTearDown(repository.close);
    final container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        lastStrapStoreProvider.overrideWithValue(
          MemoryLastStrapStore('strap-1'),
        ),
        strapAutoConnectProvider.overrideWith(_AutoConnectOff.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.dark,
          home: const DeviceScanPage(),
        ),
      ),
    );
    repository.adapter.add(HeartRateAdapterStatus.on);
    await tester.pump();
    await tester.pump();

    expect(find.text('SEARCHING FOR BLE SENSORS'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsNothing);
    expect(find.text('SCAN AGAIN'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('STRAP INSTRUCTIONS'), findsOneWidget);
    expect(find.text('No heart rate straps found.'), findsNothing);

    await tester.fling(
      find.text('SEARCHING FOR BLE SENSORS'),
      const Offset(0, 400),
      2000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Scanning for heart-rate straps nearby…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.tap(find.text('SCAN AGAIN'));
    await tester.pump();
    expect(find.text('Scanning for heart-rate straps nearby…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    repository.devices.add(const <HeartRateDevice>[
      HeartRateDevice(
        id: 'strap-1',
        name: 'Polar H10',
        connectionStatus: HeartRateConnectionStatus.disconnected,
        signalStrength: -52,
      ),
      HeartRateDevice(
        id: 'strap-2',
        name: 'Wahoo TICKR',
        connectionStatus: HeartRateConnectionStatus.disconnected,
        signalStrength: -79,
      ),
    ]);
    await tester.pump();

    expect(find.text('POLAR H10'), findsOneWidget);
    expect(find.text('CONNECT SENSOR'), findsOneWidget);
    expect(find.text('WAHOO TICKR'), findsOneWidget);
    expect(find.text('CONNECT'), findsOneWidget);
    expect(find.text('-52 dBm'), findsOneWidget);
    expect(find.text('AUTOMATIC CONNECTION'), findsOneWidget);
  });
}

class _AutoConnectOff extends StrapAutoConnectController {
  @override
  bool build() => false;
}
