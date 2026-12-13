import 'dart:async';
import 'dart:typed_data';

import 'package:fitness_challenge/features/heart_rate_monitor/data/ble_failure_mapper.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/heart_rate_data_source.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/heart_rate_packet.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:flutter/foundation.dart';
import 'package:universal_ble/universal_ble.dart';

/// Standard Heart Rate Service. Polar, Garmin, and other straps that
/// advertise 180D are found by this filter.
const String heartRateServiceUuid = '180d';
const String heartRateMeasurementUuid = '2a37';
const String bodySensorLocationUuid = '2a38';

/// Polar Measurement Data service. The official Polar app holds the strap on
/// this service, and the strap then stops advertising 180D. The system
/// connected-device list still returns it when asked for this service.
const String polarPmdServiceUuid = 'fb005c80-02e7-f387-1cad-8acd2d8df0c8';

const List<String> _connectedStrapServices = <String>[
  heartRateServiceUuid,
  polarPmdServiceUuid,
];

const Duration heartRateScanLimit = Duration(seconds: 15);
const Duration heartRateConnectTimeout = Duration(seconds: 15);

final class BleHeartRateDataSource implements HeartRateDataSource {
  BleHeartRateDataSource() {
    _availabilitySub = UniversalBle.availabilityStream.listen((
      AvailabilityState state,
    ) {
      _emitAdapter(state);
    });
    _scanSub = UniversalBle.scanStream.listen(_rememberAdvertisement);
    unawaited(_publishCurrentAdapter());
  }

  final StreamController<HeartRateAdapterStatus> _adapterController =
      StreamController<HeartRateAdapterStatus>.broadcast();
  final StreamController<bool> _scanningController =
      StreamController<bool>.broadcast();
  final StreamController<List<HeartRateDevice>> _devicesController =
      StreamController<List<HeartRateDevice>>.broadcast();
  final StreamController<HeartRateMeasurement> _measurementsController =
      StreamController<HeartRateMeasurement>.broadcast();
  final StreamController<HeartRateLinkEvent> _linkController =
      StreamController<HeartRateLinkEvent>.broadcast();

  final Map<String, BleDevice> _peripherals = <String, BleDevice>{};
  final Map<String, HeartRateDevice> _discovered = <String, HeartRateDevice>{};

  StreamSubscription<AvailabilityState>? _availabilitySub;
  StreamSubscription<BleDevice>? _scanSub;
  StreamSubscription<bool>? _connectionSub;
  StreamSubscription<Uint8List>? _valueSub;
  Timer? _scanTimer;

  /// Bumps on every notification teardown so an older drop cannot unsubscribe
  /// the subscription that a reconnect just opened.
  var _notifyGeneration = 0;
  Future<void>? _notifyRelease;

  String? _connectedId;
  var _scanning = false;
  var _userDisconnect = false;
  var _disposed = false;

  @override
  Stream<HeartRateAdapterStatus> watchAdapterStatus() {
    return _adapterController.stream;
  }

  @override
  Stream<bool> watchScanning() => _scanningController.stream;

  @override
  Stream<List<HeartRateDevice>> watchDiscoveredDevices() {
    return _devicesController.stream;
  }

  @override
  Stream<HeartRateMeasurement> watchMeasurements() {
    return _measurementsController.stream;
  }

  @override
  Stream<HeartRateLinkEvent> watchLink() => _linkController.stream;

  @override
  Future<void> startScan() async {
    if (_scanning || _disposed) {
      return;
    }
    try {
      await UniversalBle.requestPermissions();
      final availability = await UniversalBle.getBluetoothAvailabilityState();
      _emitAdapter(availability);
      final status = _mapAdapter(availability);
      if (status == HeartRateAdapterStatus.off) {
        throw const BluetoothDisabledFailure();
      }
      if (status == HeartRateAdapterStatus.unauthorized) {
        throw const PermissionDeniedFailure();
      }
      if (status == HeartRateAdapterStatus.unsupported) {
        throw const UnsupportedDeviceFailure();
      }

      _discovered.clear();
      _emitDevices();
      _setScanning(true);
      await UniversalBle.startScan(
        scanFilter: ScanFilter(withServices: <String>[heartRateServiceUuid]),
        skipDuplicates: true,
      );
      _scanTimer?.cancel();
      _scanTimer = Timer(heartRateScanLimit, () {
        unawaited(stopScan());
      });
      await _rememberSystemDevices();
    } on HeartRateFailure {
      _setScanning(false);
      rethrow;
    } on UniversalBleException catch (error) {
      _setScanning(false);
      throw mapBleFailure(error);
    }
  }

  @override
  Future<void> stopScan() async {
    _scanTimer?.cancel();
    _scanTimer = null;
    if (_scanning) {
      try {
        await UniversalBle.stopScan();
      } on UniversalBleException {
        // The scan already ended, for example because the timeout won the race.
      }
    }
    _setScanning(false);
  }

  @override
  Future<HeartRateDevice> connect(String deviceId) async {
    final peripheral = _peripherals[deviceId];
    if (peripheral == null) {
      throw const DeviceNotFoundFailure();
    }
    if (_connectedId == deviceId) {
      await _bindMeasurement(peripheral);
      return _discovered[deviceId] ??
          _deviceFor(peripheral, HeartRateConnectionStatus.connected);
    }

    await stopScan();
    _userDisconnect = false;
    await _connectionSub?.cancel();
    _connectionSub = peripheral.connectionStream.listen((bool isConnected) {
      if (_connectedId != deviceId || isConnected || _userDisconnect) {
        return;
      }
      _connectedId = null;
      unawaited(_releaseNotifications(deviceId));
      _emitLink(deviceId, HeartRateConnectionStatus.disconnected);
    });

    try {
      await peripheral.connect(timeout: heartRateConnectTimeout);
      await peripheral.discoverServices(timeout: heartRateConnectTimeout);
      await _bindMeasurement(peripheral);
      final location = await _readSensorLocation(peripheral);
      _connectedId = deviceId;
      _emitLink(deviceId, HeartRateConnectionStatus.connected);
      return _deviceFor(
        peripheral,
        HeartRateConnectionStatus.connected,
        sensorLocation: location,
      );
    } on HeartRateFailure {
      await _abandon(peripheral);
      rethrow;
    } on TimeoutException {
      await _abandon(peripheral);
      throw const ConnectionTimeoutFailure();
    } on UniversalBleException catch (error) {
      await _abandon(peripheral);
      throw mapBleFailure(error, duringConnection: true);
    }
  }

  @override
  Future<void> disconnect() async {
    final deviceId = _connectedId;
    _userDisconnect = true;
    _connectedId = null;
    await _retireNotifications(deviceId);
    await _connectionSub?.cancel();
    _connectionSub = null;
    if (deviceId == null) {
      return;
    }
    try {
      await UniversalBle.disconnect(deviceId);
    } on UniversalBleException {
      // The link is already gone.
    }
    _emitLink(deviceId, HeartRateConnectionStatus.disconnected);
  }

  @override
  Future<void> unpair(String deviceId) async {
    if (_connectedId == deviceId) {
      await disconnect();
    }
    // iOS 18+ `unpair` activates AccessorySetupKit. Without
    // NSAccessorySetupKitSupports the system aborts the process, and those
    // keys also suppress the normal Bluetooth permission this scan needs.
    // A strap found by scanning has no AccessorySetupKit bond to remove.
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      try {
        await UniversalBle.unpair(deviceId);
      } on UniversalBleException {
        // The phone may already have dropped the bond.
      }
    }
    _peripherals.remove(deviceId);
    _discovered.remove(deviceId);
    _emitDevices();
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await stopScan();
    await disconnect();
    await _availabilitySub?.cancel();
    await _scanSub?.cancel();
    await _adapterController.close();
    await _scanningController.close();
    await _devicesController.close();
    await _measurementsController.close();
    await _linkController.close();
  }

  /// Subscribes to heart-rate notifications after any in-flight teardown from
  /// a drop has finished. Otherwise that teardown unsubscribes the new link
  /// and the strap looks connected while no beats arrive.
  Future<void> _bindMeasurement(BleDevice peripheral) async {
    final measurement = await peripheral.getCharacteristic(
      heartRateMeasurementUuid,
      service: heartRateServiceUuid,
      timeout: heartRateConnectTimeout,
    );
    await _retireNotifications(peripheral.deviceId);
    _valueSub = measurement.onValueReceived.listen((List<int> bytes) {
      final parsed = parseHeartRateMeasurement(bytes, DateTime.now());
      if (parsed == null || _measurementsController.isClosed) {
        return;
      }
      _measurementsController.add(parsed);
    });
    await _subscribe(measurement);
  }

  Future<void> _retireNotifications(String? deviceId) async {
    final pending = _notifyRelease;
    if (pending != null) {
      await pending;
    }
    await _releaseNotifications(deviceId);
  }

  Future<void> _subscribe(BleCharacteristic measurement) async {
    if (measurement.notifications.isSupported) {
      await measurement.notifications.subscribe(
        timeout: heartRateConnectTimeout,
      );
      return;
    }
    if (measurement.indications.isSupported) {
      await measurement.indications.subscribe(timeout: heartRateConnectTimeout);
      return;
    }
    throw const NotificationSubscriptionFailure();
  }

  Future<HeartRateSensorLocation?> _readSensorLocation(BleDevice device) async {
    try {
      final characteristic = await device.getCharacteristic(
        bodySensorLocationUuid,
        service: heartRateServiceUuid,
        timeout: heartRateConnectTimeout,
      );
      if (!characteristic.properties.contains(CharacteristicProperty.read)) {
        return null;
      }
      final bytes = await characteristic.read(timeout: heartRateConnectTimeout);
      if (bytes.isEmpty) {
        return null;
      }
      return _sensorLocation(bytes.first);
    } on UniversalBleException {
      // Body sensor location is optional. A missing characteristic is normal.
      return null;
    }
  }

  Future<void> _rememberSystemDevices() async {
    try {
      final devices = await UniversalBle.getSystemDevices(
        withServices: _connectedStrapServices,
      );
      for (final device in devices) {
        _rememberAdvertisement(device);
      }
    } on UniversalBleException {
      // System devices are a bonus. The active scan is the path that matters.
    }
  }

  void _rememberAdvertisement(BleDevice device) {
    _peripherals[device.deviceId] = device;
    final status = device.deviceId == _connectedId
        ? HeartRateConnectionStatus.connected
        : HeartRateConnectionStatus.disconnected;
    _discovered[device.deviceId] = _deviceFor(device, status);
    _emitDevices();
  }

  HeartRateDevice _deviceFor(
    BleDevice device,
    HeartRateConnectionStatus status, {
    HeartRateSensorLocation? sensorLocation,
  }) {
    final name = device.name?.trim();
    return HeartRateDevice(
      id: device.deviceId,
      name: name == null || name.isEmpty ? 'Unknown strap' : name,
      connectionStatus: status,
      signalStrength: device.rssi,
      sensorLocation: sensorLocation,
    );
  }

  void _emitDevices() {
    if (_devicesController.isClosed) {
      return;
    }
    final devices = _discovered.values.toList()
      ..sort((HeartRateDevice a, HeartRateDevice b) {
        final left = a.signalStrength;
        final right = b.signalStrength;
        if (left == null && right == null) {
          return 0;
        }
        if (left == null) {
          return 1;
        }
        if (right == null) {
          return -1;
        }
        return right.compareTo(left);
      });
    _devicesController.add(List<HeartRateDevice>.unmodifiable(devices));
  }

  void _emitLink(String deviceId, HeartRateConnectionStatus status) {
    if (_linkController.isClosed) {
      return;
    }
    _linkController.add(HeartRateLinkEvent(deviceId: deviceId, status: status));
  }

  void _setScanning(bool scanning) {
    _scanning = scanning;
    if (!_scanningController.isClosed) {
      _scanningController.add(scanning);
    }
  }

  Future<void> _publishCurrentAdapter() async {
    try {
      final state = await UniversalBle.getBluetoothAvailabilityState();
      _emitAdapter(state);
    } on UniversalBleException {
      _addAdapter(HeartRateAdapterStatus.unknown);
    }
  }

  void _emitAdapter(AvailabilityState state) {
    _addAdapter(_mapAdapter(state));
  }

  void _addAdapter(HeartRateAdapterStatus status) {
    if (status == HeartRateAdapterStatus.off) {
      _radioTurnedOff();
    }
    if (!_adapterController.isClosed) {
      _adapterController.add(status);
    }
  }

  /// The phone radio is gone. Drop the scan and the strap link so the next
  /// power-on can connect again instead of trusting a dead session.
  void _radioTurnedOff() {
    _scanTimer?.cancel();
    _scanTimer = null;
    if (_scanning) {
      _setScanning(false);
      unawaited(_stopScanQuietly());
    }
    final deviceId = _connectedId;
    if (deviceId == null) {
      return;
    }
    _connectedId = null;
    unawaited(_releaseNotifications(deviceId));
    _emitLink(deviceId, HeartRateConnectionStatus.disconnected);
  }

  Future<void> _stopScanQuietly() async {
    try {
      await UniversalBle.stopScan();
    } on UniversalBleException {
      // The radio is already off.
    }
  }

  HeartRateAdapterStatus _mapAdapter(AvailabilityState state) {
    return switch (state) {
      AvailabilityState.poweredOn => HeartRateAdapterStatus.on,
      AvailabilityState.poweredOff => HeartRateAdapterStatus.off,
      AvailabilityState.unauthorized => HeartRateAdapterStatus.unauthorized,
      AvailabilityState.unsupported => HeartRateAdapterStatus.unsupported,
      AvailabilityState.unknown ||
      AvailabilityState.resetting => HeartRateAdapterStatus.unknown,
    };
  }

  HeartRateSensorLocation? _sensorLocation(int value) {
    return switch (value) {
      0 => HeartRateSensorLocation.other,
      1 => HeartRateSensorLocation.chest,
      2 => HeartRateSensorLocation.wrist,
      3 => HeartRateSensorLocation.finger,
      4 => HeartRateSensorLocation.hand,
      5 => HeartRateSensorLocation.earLobe,
      6 => HeartRateSensorLocation.foot,
      _ => null,
    };
  }

  Future<void> _releaseNotifications(String? deviceId) {
    final generation = ++_notifyGeneration;
    final subscription = _valueSub;
    _valueSub = null;
    final pending = _finishRelease(deviceId, generation, subscription);
    _notifyRelease = pending;
    return pending;
  }

  Future<void> _finishRelease(
    String? deviceId,
    int generation,
    StreamSubscription<Uint8List>? subscription,
  ) async {
    await subscription?.cancel();
    if (generation != _notifyGeneration || deviceId == null) {
      return;
    }
    try {
      await UniversalBle.unsubscribe(
        deviceId,
        heartRateServiceUuid,
        heartRateMeasurementUuid,
      );
    } on UniversalBleException {
      // Unsubscribing a link that is already down is not a user-facing error.
    }
  }

  Future<void> _abandon(BleDevice device) async {
    _connectedId = null;
    await _retireNotifications(device.deviceId);
    try {
      await device.disconnect();
    } on UniversalBleException {
      // The connection never completed.
    }
  }
}
