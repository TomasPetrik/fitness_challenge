import 'dart:async';

import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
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

  /// Unpaired in this launch. A later search can list them; they do not connect
  /// on their own until the user chooses one.
  final Set<String> _noAutoConnect = <String>{};
  var _disconnecting = false;
  var _holdingScan = false;
  var _autoAttempted = false;
  String? _preferredId;
  String? _connectingId;

  /// Pulse kept across an unexpected drop so the training curve survives
  /// the reconnect. A manual disconnect clears it.
  HeartRateSession? _carriedSession;
  String? _carriedDeviceId;
  DateTime? _carriedConnectedAt;
  HeartRateDevice? _carriedDevice;
  Timer? _reconnectTimer;

  static const Duration _reconnectDelay = Duration(seconds: 3);

  bool get _autoConnect => ref.read(strapAutoConnectProvider);

  bool get _pendingReconnect =>
      _carriedDeviceId != null && _autoConnect && !_disconnecting;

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
      _reconnectTimer?.cancel();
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
    _showSearching();
    try {
      await ref.read(heartRateRepositoryProvider).startScan();
    } on HeartRateFailure catch (failure) {
      if (state is HeartRateMonitorLive ||
          state is HeartRateMonitorConnecting) {
        return;
      }
      if (_pendingReconnect) {
        _emitReconnecting();
        unawaited(_afterReconnectAttempt(failure));
        return;
      }
      _showFailure(failure);
    }
  }

  /// Stops the current search and starts another, keeping the progress visible.
  Future<void> restartScan() async {
    _holdingScan = true;
    _showSearching();
    try {
      await stopScan();
      await startScan();
    } on HeartRateFailure catch (failure) {
      _showFailure(failure);
    } finally {
      _holdingScan = false;
    }
  }

  Future<void> stopScan() {
    return ref.read(heartRateRepositoryProvider).stopScan();
  }

  Future<void> connect(String deviceId) async {
    _noAutoConnect.remove(deviceId);
    if (_connectingId == deviceId) {
      return;
    }
    final current = state;
    if (current is HeartRateMonitorConnecting) {
      return;
    }
    if (current is HeartRateMonitorLive && current.device.id == deviceId) {
      try {
        await ref.read(heartRateRepositoryProvider).connect(deviceId);
      } on HeartRateFailure catch (failure) {
        _showFailure(failure);
      }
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
    final resuming =
        _pendingReconnect && deviceId == _carriedDeviceId && _carriedSession != null;
    if (resuming) {
      _emitReconnecting(device);
    } else {
      _emit(HeartRateMonitorConnecting(device: device, devices: _devices));
    }
    _connectingId = deviceId;
    try {
      final connected = await ref
          .read(heartRateRepositoryProvider)
          .connect(deviceId);
      final restore = _carriedDeviceId == connected.id;
      _emit(
        HeartRateMonitorLive(
          device: connected,
          session: restore
              ? (_carriedSession ?? const HeartRateSession.empty())
              : const HeartRateSession.empty(),
          connectedAt: restore
              ? (_carriedConnectedAt ?? DateTime.now())
              : DateTime.now(),
        ),
      );
      _cancelReconnect();
      _clearCarried();
      final String? previous = _preferredId;
      _preferredId = connected.id;
      try {
        await ref.read(lastStrapStoreProvider).write(connected.id);
        ref.invalidate(lastStrapIdProvider);
      } on Object {
        // The link still works for this launch if the id cannot be stored.
      }
      try {
        await _saveConnected(connected, previous);
        ref.invalidate(savedStrapsProvider);
      } on Object {
        // A missed write only hides the strap from Settings until the next link.
      }
    } on HeartRateFailure catch (failure) {
      if (_pendingReconnect && deviceId == _carriedDeviceId) {
        _emitReconnecting(device);
        unawaited(_afterReconnectAttempt(failure));
        return;
      }
      _showFailure(failure);
    } finally {
      if (_connectingId == deviceId) {
        _connectingId = null;
      }
    }
  }

  Future<void> _saveConnected(
    HeartRateDevice device,
    String? previousId,
  ) async {
    final SavedStrapsStore store = ref.read(savedStrapsStoreProvider);
    final List<SavedStrap> current = await store.read();
    final List<SavedStrap> next = <SavedStrap>[
      SavedStrap(id: device.id, name: device.name),
      for (final SavedStrap strap in current)
        if (strap.id != device.id) strap,
    ];
    if (current.isEmpty && previousId != null && previousId != device.id) {
      next.add(SavedStrap(id: previousId, name: ''));
    }
    await store.write(next);
    _publishStraps(next);
  }

  Future<void> removePairing(String deviceId) async {
    _noAutoConnect.add(deviceId);
    _disconnecting = true;
    final bool restartSearch = state is HeartRateMonitorScanning;
    if (_preferredId == deviceId) {
      _preferredId = null;
    }
    try {
      try {
        final SavedStrapsStore store = ref.read(savedStrapsStoreProvider);
        final List<SavedStrap> current = await store.read();
        final List<SavedStrap> remaining = <SavedStrap>[
          for (final SavedStrap strap in current)
            if (strap.id != deviceId) strap,
        ];
        await store.write(remaining);
        _publishStraps(remaining);
        ref.invalidate(savedStrapsProvider);
      } on Object {
        // Removing the saved strap failed. The phone bond is still cleared.
      }
      final stored = await ref.read(lastStrapStoreProvider).read();
      if (stored == deviceId) {
        await ref.read(lastStrapStoreProvider).clear();
        ref.invalidate(lastStrapIdProvider);
      }
      try {
        await ref.read(heartRateRepositoryProvider).unpair(deviceId);
      } on Object {
        // The bond may already be gone.
      }
      _devices = <HeartRateDevice>[
        for (final HeartRateDevice device in _devices)
          if (device.id != deviceId) device,
      ];
      final current = state;
      if (current is HeartRateMonitorLive && current.device.id == deviceId ||
          current is HeartRateMonitorConnecting &&
              current.device.id == deviceId) {
        _emit(HeartRateMonitorReady(devices: _devices));
        return;
      }
      _republish(_devices);
      if (restartSearch) {
        await restartScan();
      }
    } finally {
      _disconnecting = false;
    }
  }

  void _publishStraps(List<SavedStrap> straps) {
    ref.read(appSettingsPublisherProvider)(
      AppSettings(straps: strapListText(straps)),
    );
  }

  Future<void> disconnect() async {
    _disconnecting = true;
    _cancelReconnect();
    _clearCarried();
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
        _carryLive();
        _autoAttempted = false;
        _emit(const HeartRateMonitorBluetoothOff());
      case HeartRateAdapterStatus.unauthorized:
        _emit(const HeartRateMonitorPermissionDenied());
      case HeartRateAdapterStatus.unsupported:
        _showFailure(const UnsupportedDeviceFailure());
      case HeartRateAdapterStatus.on:
        if (state is HeartRateMonitorChecking ||
            state is HeartRateMonitorBluetoothOff ||
            state is HeartRateMonitorPermissionDenied) {
          _autoAttempted = false;
          if (_pendingReconnect) {
            _emitReconnecting();
            unawaited(_resumeStrapLink());
          } else {
            _emit(HeartRateMonitorReady(devices: _devices));
            _beginAutoConnect();
          }
        }
      case HeartRateAdapterStatus.unknown:
        break;
    }
  }

  void _onScanning(bool scanning) {
    if (scanning) {
      if (state is! HeartRateMonitorLive &&
          state is! HeartRateMonitorConnecting) {
        if (_pendingReconnect) {
          _emitReconnecting();
        } else {
          _emit(HeartRateMonitorScanning(devices: _devices));
        }
      }
      return;
    }
    if (_holdingScan) {
      return;
    }
    if (state is HeartRateMonitorScanning) {
      _emit(HeartRateMonitorReady(devices: _devices));
    }
    if (_pendingReconnect && state is! HeartRateMonitorLive) {
      _emitReconnecting();
      _scheduleReconnect();
    }
  }

  void _onDevices(List<HeartRateDevice> devices) {
    _devices = devices;
    _republish(_devices);
    unawaited(_connectRemembered(_devices));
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
      _carryLive();
      _autoAttempted = false;
      _emitReconnecting();
      unawaited(_resumeStrapLink());
    }
  }

  void _carryLive() {
    final current = state;
    if (current is! HeartRateMonitorLive) {
      return;
    }
    _carriedSession = current.session;
    _carriedDeviceId = current.device.id;
    _carriedConnectedAt = current.connectedAt;
    _carriedDevice = current.device;
  }

  void _clearCarried() {
    _carriedSession = null;
    _carriedDeviceId = null;
    _carriedConnectedAt = null;
    _carriedDevice = null;
  }

  void _emitReconnecting([HeartRateDevice? device]) {
    final strap = device ?? _carriedDevice;
    if (strap == null) {
      _emit(HeartRateMonitorReady(devices: _devices));
      return;
    }
    _emit(
      HeartRateMonitorReconnecting(
        device: strap,
        session: _carriedSession ?? const HeartRateSession.empty(),
        connectedAt: _carriedConnectedAt ?? DateTime.now(),
        devices: _devices,
      ),
    );
  }

  void _cancelReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    if (!_pendingReconnect) {
      return;
    }
    _reconnectTimer = Timer(_reconnectDelay, () {
      unawaited(_resumeStrapLink());
    });
  }

  Future<void> _resumeStrapLink() async {
    if (!_pendingReconnect) {
      return;
    }
    if (state is HeartRateMonitorLive) {
      return;
    }
    final id = _carriedDeviceId;
    if (id == null || _noAutoConnect.contains(id)) {
      return;
    }
    await connect(id);
  }

  Future<void> _afterReconnectAttempt(HeartRateFailure failure) async {
    if (!_pendingReconnect) {
      return;
    }
    switch (failure) {
      case BluetoothDisabledFailure():
      case PermissionDeniedFailure():
        return;
      default:
        break;
    }
    try {
      await startScan();
    } on HeartRateFailure {
      // The scan will be retried on the reconnect timer.
    }
    _scheduleReconnect();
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
        if (_pendingReconnect) {
          _emitReconnecting();
          unawaited(_afterReconnectAttempt(failure));
          return;
        }
        _emit(HeartRateMonitorFailure(failure, devices: _devices));
    }
  }

  void _showSearching() {
    switch (state) {
      case HeartRateMonitorLive() ||
          HeartRateMonitorConnecting() ||
          HeartRateMonitorReconnecting() ||
          HeartRateMonitorBluetoothOff() ||
          HeartRateMonitorPermissionDenied():
        return;
      case HeartRateMonitorChecking() ||
          HeartRateMonitorReady() ||
          HeartRateMonitorScanning() ||
          HeartRateMonitorFailure():
        _emit(HeartRateMonitorScanning(devices: _devices));
    }
  }

  void _republish(List<HeartRateDevice> devices) {
    switch (state) {
      case HeartRateMonitorScanning():
        _emit(HeartRateMonitorScanning(devices: devices));
      case HeartRateMonitorReady():
        _emit(HeartRateMonitorReady(devices: devices));
      case HeartRateMonitorConnecting(:final device):
        _emit(HeartRateMonitorConnecting(device: device, devices: devices));
      case HeartRateMonitorFailure(:final failure):
        _emit(HeartRateMonitorFailure(failure, devices: devices));
      case HeartRateMonitorReconnecting(
        :final device,
        :final session,
        :final connectedAt,
      ):
        _emit(
          HeartRateMonitorReconnecting(
            device: device,
            session: session,
            connectedAt: connectedAt,
            devices: devices,
          ),
        );
      case HeartRateMonitorLive() ||
          HeartRateMonitorChecking() ||
          HeartRateMonitorBluetoothOff() ||
          HeartRateMonitorPermissionDenied():
        break;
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
    if (_pendingReconnect) {
      unawaited(_resumeStrapLink());
      return;
    }
    unawaited(startScan());
  }

  Future<void> _connectRemembered(List<HeartRateDevice> devices) async {
    if (!_autoConnect) {
      return;
    }
    if (state is HeartRateMonitorLive || state is HeartRateMonitorConnecting) {
      return;
    }
    final carried = _carriedDeviceId;
    if (carried != null) {
      if (_noAutoConnect.contains(carried)) {
        return;
      }
      await connect(carried);
      return;
    }
    if (_autoAttempted || devices.isEmpty) {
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
    if (target == null || _noAutoConnect.contains(target.id)) {
      return;
    }
    _autoAttempted = true;
    await connect(target.id);
  }
}
