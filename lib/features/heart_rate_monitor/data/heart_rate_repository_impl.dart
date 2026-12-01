import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/data/heart_rate_data_source.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_repository.dart';

final class HeartRateRepositoryImpl implements HeartRateRepository {
  HeartRateRepositoryImpl(this._source) {
    _scanSub = _source.watchScanning().listen((bool isScanning) {
      _scanInProgress = isScanning;
    });
    _linkSub = _source.watchLink().listen((HeartRateLinkEvent event) {
      if (event.status == HeartRateConnectionStatus.disconnected &&
          event.deviceId == _connectedId) {
        _connectedId = null;
        _connectedDevice = null;
      }
    });
  }

  final HeartRateDataSource _source;
  StreamSubscription<bool>? _scanSub;
  StreamSubscription<HeartRateLinkEvent>? _linkSub;
  var _scanInProgress = false;
  String? _connectedId;
  HeartRateDevice? _connectedDevice;

  @override
  Stream<HeartRateAdapterStatus> watchAdapterStatus() {
    return _source.watchAdapterStatus();
  }

  @override
  Stream<bool> watchScanning() => _source.watchScanning();

  @override
  Stream<List<HeartRateDevice>> watchDiscoveredDevices() {
    return _source.watchDiscoveredDevices();
  }

  @override
  Stream<HeartRateMeasurement> watchMeasurements() {
    return _source.watchMeasurements();
  }

  @override
  Stream<HeartRateLinkEvent> watchLink() => _source.watchLink();

  @override
  Future<void> startScan() async {
    if (_scanInProgress) {
      return;
    }
    _scanInProgress = true;
    try {
      await _source.startScan();
    } on HeartRateFailure {
      _scanInProgress = false;
      rethrow;
    }
  }

  @override
  Future<void> stopScan() async {
    await _source.stopScan();
    _scanInProgress = false;
  }

  @override
  Future<HeartRateDevice> connect(String deviceId) async {
    if (_connectedId == deviceId && _connectedDevice != null) {
      return _connectedDevice!;
    }
    // The radio holds one link. Drop the previous strap before opening
    // the next one. If the new connection fails, nothing stays connected.
    if (_connectedId != null) {
      await disconnect();
    }
    try {
      final device = await _source.connect(deviceId);
      _connectedId = device.id;
      _connectedDevice = device;
      return device;
    } on HeartRateFailure {
      _connectedId = null;
      _connectedDevice = null;
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    await _source.disconnect();
    _connectedId = null;
    _connectedDevice = null;
  }

  @override
  Future<void> unpair(String deviceId) async {
    await _source.unpair(deviceId);
    if (_connectedId == deviceId) {
      _connectedId = null;
      _connectedDevice = null;
    }
  }

  @override
  void dispose() {
    unawaited(_scanSub?.cancel());
    unawaited(_linkSub?.cancel());
  }
}
