import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_session.dart';

enum HeartRatePhase {
  checking,
  bluetoothOff,
  permissionDenied,
  ready,
  scanning,
  connecting,
  live,
  reconnecting,
  failure,
}

sealed class HeartRateMonitorState {
  const HeartRateMonitorState();

  HeartRatePhase get phase;

  List<HeartRateDevice> get devices => const <HeartRateDevice>[];
}

final class HeartRateMonitorChecking extends HeartRateMonitorState {
  const HeartRateMonitorChecking();

  @override
  HeartRatePhase get phase => HeartRatePhase.checking;
}

final class HeartRateMonitorBluetoothOff extends HeartRateMonitorState {
  const HeartRateMonitorBluetoothOff();

  @override
  HeartRatePhase get phase => HeartRatePhase.bluetoothOff;
}

final class HeartRateMonitorPermissionDenied extends HeartRateMonitorState {
  const HeartRateMonitorPermissionDenied();

  @override
  HeartRatePhase get phase => HeartRatePhase.permissionDenied;
}

final class HeartRateMonitorReady extends HeartRateMonitorState {
  const HeartRateMonitorReady({this.devices = const <HeartRateDevice>[]});

  @override
  final List<HeartRateDevice> devices;

  @override
  HeartRatePhase get phase => HeartRatePhase.ready;
}

final class HeartRateMonitorScanning extends HeartRateMonitorState {
  const HeartRateMonitorScanning({this.devices = const <HeartRateDevice>[]});

  @override
  final List<HeartRateDevice> devices;

  @override
  HeartRatePhase get phase => HeartRatePhase.scanning;
}

final class HeartRateMonitorConnecting extends HeartRateMonitorState {
  const HeartRateMonitorConnecting({
    required this.device,
    this.devices = const <HeartRateDevice>[],
  });

  final HeartRateDevice device;

  @override
  final List<HeartRateDevice> devices;

  @override
  HeartRatePhase get phase => HeartRatePhase.connecting;
}

final class HeartRateMonitorLive extends HeartRateMonitorState {
  const HeartRateMonitorLive({
    required this.device,
    required this.session,
    required this.connectedAt,
  });

  final HeartRateDevice device;
  final HeartRateSession session;
  final DateTime connectedAt;

  @override
  HeartRatePhase get phase => HeartRatePhase.live;
}

/// Strap dropped out of range; the session curve stays while the radio retries.
final class HeartRateMonitorReconnecting extends HeartRateMonitorState {
  const HeartRateMonitorReconnecting({
    required this.device,
    required this.session,
    required this.connectedAt,
    this.devices = const <HeartRateDevice>[],
  });

  final HeartRateDevice device;
  final HeartRateSession session;
  final DateTime connectedAt;

  @override
  final List<HeartRateDevice> devices;

  @override
  HeartRatePhase get phase => HeartRatePhase.reconnecting;
}

final class HeartRateMonitorFailure extends HeartRateMonitorState {
  const HeartRateMonitorFailure(
    this.failure, {
    this.devices = const <HeartRateDevice>[],
  });

  final HeartRateFailure failure;

  @override
  final List<HeartRateDevice> devices;

  @override
  HeartRatePhase get phase => HeartRatePhase.failure;
}
