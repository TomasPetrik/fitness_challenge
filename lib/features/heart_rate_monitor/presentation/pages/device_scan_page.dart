import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/heart_rate_failure_text.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_device_tile.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceScanPage extends ConsumerWidget {
  const DeviceScanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(heartRateMonitorProvider);
    final scanning = state is HeartRateMonitorScanning;
    final connectingId = state is HeartRateMonitorConnecting
        ? state.device.id
        : null;
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(darkTitle: l10n.appBarBleScan),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(top: glassTopInset(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(_statusText(l10n, state)),
              if (state is HeartRateMonitorFailure)
                Text(heartRateFailureText(l10n, state.failure)),
              FilledButton(
                onPressed: () {
                  final notifier = ref.read(heartRateMonitorProvider.notifier);
                  if (scanning) {
                    unawaited(notifier.stopScan());
                  } else {
                    unawaited(notifier.startScan());
                  }
                },
                child: Text(scanning ? l10n.stop : l10n.scan),
              ),
              if (scanning) const LinearProgressIndicator(),
              Expanded(
                child: _DeviceList(state: state, connectingId: connectingId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceList extends ConsumerWidget {
  const _DeviceList({required this.state, required this.connectingId});

  final HeartRateMonitorState state;
  final String? connectingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = state.devices;
    if (devices.isEmpty) {
      return Center(child: Text(context.l10n.noStrapsFound));
    }
    return ListView.builder(
      itemCount: devices.length,
      itemBuilder: (BuildContext context, int index) {
        final device = devices[index];
        return HeartRateDeviceTile(
          key: ValueKey<String>(device.id),
          device: device,
          isConnecting: connectingId == device.id,
          onConnect: connectingId == null
              ? () {
                  unawaited(
                    ref
                        .read(heartRateMonitorProvider.notifier)
                        .connect(device.id),
                  );
                }
              : null,
        );
      },
    );
  }
}

String _statusText(AppLocalizations l10n, HeartRateMonitorState state) {
  return switch (state) {
    HeartRateMonitorChecking() => l10n.checkingBluetooth,
    HeartRateMonitorBluetoothOff() => l10n.bluetoothOff,
    HeartRateMonitorPermissionDenied() => l10n.bluetoothPermissionRequired,
    HeartRateMonitorScanning() => l10n.scanning,
    HeartRateMonitorConnecting() => l10n.connecting,
    HeartRateMonitorLive() => l10n.strapConnected,
    HeartRateMonitorReady() || HeartRateMonitorFailure() => l10n.readyToScan,
  };
}
