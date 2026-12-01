import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_session.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final heartRateMonitorProvider =
    NotifierProvider<HeartRateMonitorController, HeartRateMonitorState>(
      HeartRateMonitorController.new,
    );

/// Whether a known strap should connect on its own. Off after a manual disconnect.
final strapAutoConnectProvider =
    NotifierProvider<StrapAutoConnectController, bool>(
      StrapAutoConnectController.new,
    );

class StrapAutoConnectController extends Notifier<bool> {
  @override
  bool build() => true;

  void setEnabled(bool enabled) {
    state = enabled;
  }
}

class HeartRateMonitorController extends Notifier<HeartRateMonitorState> {
  List<HeartRateDevice> _devices = const <HeartRateDevice>[];
  var _disconnecting = false;
  var _autoAttempted = false;
  String? _preferredId;

  bool get _autoConnect => ref.read(strapAutoConnectProvider);

  void setAutoConnect(bool enabled) {
    ref.read(strapAutoConnectProvider.notifier).setEnabled(enabled);
    if (!enabled) {
      return;
    }
    _autoAttempted = false;
    _beginAutoConnect();
  }

  @override
  HeartRateMonitorState build() {
    final repository = ref.watch(heartRateRepositoryProvider);
    final adapterSub = repository.watchAdapterStatus().listen(
      _onAdapter,
      onError: _onStreamError,
    );
    final scanSub = repository.watchScanning().listen(
      _onScanning,
      onError: _onStreamError,
    );
    final deviceSub = repository.watchDiscoveredDevices().listen(
      _onDevices,
      onError: _onStreamError,
    );
    final measurementSub = repository.watchMeasurements().listen(
      _onMeasurement,
      onError: _onStreamError,
    );
    final linkSub = repository.watchLink().listen(
      _onLink,
      onError: _onStreamError,
    );
    ref.onDispose(() {
      unawaited(adapterSub.cancel());
      unawaited(scanSub.cancel());
      unawaited(deviceSub.cancel());
      unawaited(measurementSub.cancel());
      unawaited(linkSub.cancel());
    });
    unawaited(_rememberedStrap());
    return const HeartRateMonitorChecking();
  }

  Future<void> _rememberedStrap() async {
    try {
      _preferredId = await ref.read(lastStrapStoreProvider).read();
    } on Object {
      _preferredId = null;
    }
    if (state is HeartRateMonitorReady) {
      _beginAutoConnect();
    }
  }

  Future<void> startScan() async {
    try {
      await ref.read(heartRateRepositoryProvider).startScan();
    } on HeartRateFailure catch (failure) {
      _showFailure(failure);
    }
  }

  Future<void> stopScan() {
    return ref.read(heartRateRepositoryProvider).stopScan();
  }

  Future<void> connect(String deviceId) async {
    final current = state;
    if (current is HeartRateMonitorConnecting) {
      return;
    }
    if (current is HeartRateMonitorLive && current.device.id == deviceId) {
      return;
    }
    final known = _devices.where((HeartRateDevice device) {
      return device.id == deviceId;
    });
    final device = known.isEmpty
        ? HeartRateDevice(
            id: deviceId,
            name: 'Unknown strap',
            connectionStatus: HeartRateConnectionStatus.connecting,
          )
        : known.first;
    _emit(HeartRateMonitorConnecting(device: device, devices: _devices));
    try {
      final connected = await ref
          .read(heartRateRepositoryProvider)
          .connect(deviceId);
      _emit(
        HeartRateMonitorLive(
          device: connected,
          session: const HeartRateSession.empty(),
          connectedAt: DateTime.now(),
        ),
      );
      _preferredId = connected.id;
      try {
        await ref.read(lastStrapStoreProvider).write(connected.id);
        ref.invalidate(lastStrapIdProvider);
      } on Object {
        // The link still works for this launch if the id cannot be stored.
      }
    } on HeartRateFailure catch (failure) {
      _showFailure(failure);
    }
  }

  Future<void> disconnect() async {
    _disconnecting = true;
    ref.read(strapAutoConnectProvider.notifier).setEnabled(false);
    try {
      await ref.read(heartRateRepositoryProvider).disconnect();
      _emit(HeartRateMonitorReady(devices: _devices));
    } on HeartRateFailure catch (failure) {
      _showFailure(failure);
    } finally {
      _disconnecting = false;
    }
  }

  void _onAdapter(HeartRateAdapterStatus status) {
    switch (status) {
      case HeartRateAdapterStatus.off:
        _emit(const HeartRateMonitorBluetoothOff());
      case HeartRateAdapterStatus.unauthorized:
        _emit(const HeartRateMonitorPermissionDenied());
      case HeartRateAdapterStatus.unsupported:
        _showFailure(const UnsupportedDeviceFailure());
      case HeartRateAdapterStatus.on:
        if (state is HeartRateMonitorChecking ||
            state is HeartRateMonitorBluetoothOff ||
            state is HeartRateMonitorPermissionDenied) {
          _emit(HeartRateMonitorReady(devices: _devices));
          _beginAutoConnect();
        }
      case HeartRateAdapterStatus.unknown:
        break;
    }
  }

  void _onScanning(bool scanning) {
    if (scanning) {
      if (state is! HeartRateMonitorLive &&
          state is! HeartRateMonitorConnecting) {
        _emit(HeartRateMonitorScanning(devices: _devices));
      }
      return;
    }
    if (state is HeartRateMonitorScanning) {
      _emit(HeartRateMonitorReady(devices: _devices));
    }
  }

  void _onDevices(List<HeartRateDevice> devices) {
    _devices = devices;
    switch (state) {
      case HeartRateMonitorScanning():
        _emit(HeartRateMonitorScanning(devices: devices));
      case HeartRateMonitorReady():
        _emit(HeartRateMonitorReady(devices: devices));
      case HeartRateMonitorConnecting(:final device):
        _emit(HeartRateMonitorConnecting(device: device, devices: devices));
      case HeartRateMonitorFailure(:final failure):
        _emit(HeartRateMonitorFailure(failure, devices: devices));
      case HeartRateMonitorChecking() ||
          HeartRateMonitorBluetoothOff() ||
          HeartRateMonitorPermissionDenied() ||
          HeartRateMonitorLive():
        break;
    }
    unawaited(_connectRemembered(devices));
  }

  void _onMeasurement(HeartRateMeasurement measurement) {
    final current = state;
    if (current is! HeartRateMonitorLive) {
      return;
    }
    _emit(
      HeartRateMonitorLive(
        device: current.device,
        connectedAt: current.connectedAt,
        session: current.session.add(measurement),
      ),
    );
  }

  void _onLink(HeartRateLinkEvent event) {
    if (_disconnecting) {
      return;
    }
    if (event.status == HeartRateConnectionStatus.disconnected &&
        state is HeartRateMonitorLive) {
      _autoAttempted = false;
      _emit(HeartRateMonitorReady(devices: _devices));
      _beginAutoConnect();
    }
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    if (error is HeartRateFailure) {
      _showFailure(error);
      return;
    }
    _showFailure(const ScanFailedFailure());
  }

  void _showFailure(HeartRateFailure failure) {
    switch (failure) {
      case BluetoothDisabledFailure():
        _emit(const HeartRateMonitorBluetoothOff());
      case PermissionDeniedFailure():
        _emit(const HeartRateMonitorPermissionDenied());
      case ScanFailedFailure() ||
          DeviceNotFoundFailure() ||
          ConnectionTimeoutFailure() ||
          ConnectionFailedFailure() ||
          MissingHeartRateServiceFailure() ||
          NotificationSubscriptionFailure() ||
          UnexpectedDisconnectionFailure() ||
          UnsupportedDeviceFailure():
        _emit(HeartRateMonitorFailure(failure, devices: _devices));
    }
  }

  void _emit(HeartRateMonitorState next) {
    if (!ref.mounted) {
      return;
    }
    state = next;
  }

  void _beginAutoConnect() {
    if (!_autoConnect || _autoAttempted) {
      return;
    }
    if (state is HeartRateMonitorLive || state is HeartRateMonitorConnecting) {
      return;
    }
    unawaited(startScan());
  }

  Future<void> _connectRemembered(List<HeartRateDevice> devices) async {
    if (!_autoConnect || _autoAttempted || devices.isEmpty) {
      return;
    }
    if (state is HeartRateMonitorLive || state is HeartRateMonitorConnecting) {
      return;
    }
    final preferred = _preferredId;
    final HeartRateDevice? target;
    if (preferred != null) {
      final known = devices.where((HeartRateDevice device) {
        return device.id == preferred;
      });
      target = known.isEmpty ? null : known.first;
    } else if (devices.length == 1) {
      target = devices.single;
    } else {
      target = null;
    }
    if (target == null) {
      return;
    }
    _autoAttempted = true;
    await connect(target.id);
  }
}
