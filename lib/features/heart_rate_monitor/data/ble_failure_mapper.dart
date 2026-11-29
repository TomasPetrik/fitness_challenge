import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:universal_ble/universal_ble.dart';

HeartRateFailure mapBleFailure(
  UniversalBleException error, {
  bool duringConnection = false,
}) {
  return switch (error.code) {
    UniversalBleErrorCode.bluetoothNotEnabled ||
    UniversalBleErrorCode.bluetoothNotAvailable =>
      const BluetoothDisabledFailure(),
    UniversalBleErrorCode.bluetoothNotAllowed ||
    UniversalBleErrorCode.bluetoothUnauthorized =>
      const PermissionDeniedFailure(),
    UniversalBleErrorCode.deviceNotFound => const DeviceNotFoundFailure(),
    UniversalBleErrorCode.connectionTimeout ||
    UniversalBleErrorCode.operationTimeout => const ConnectionTimeoutFailure(),
    UniversalBleErrorCode.serviceNotFound ||
    UniversalBleErrorCode.characteristicNotFound =>
      const MissingHeartRateServiceFailure(),
    UniversalBleErrorCode.characteristicDoesNotSupportNotify ||
    UniversalBleErrorCode.characteristicDoesNotSupportIndicate =>
      const NotificationSubscriptionFailure(),
    UniversalBleErrorCode.notSupported => const UnsupportedDeviceFailure(),
    UniversalBleErrorCode.connectionFailed ||
    UniversalBleErrorCode.connectionRejected ||
    UniversalBleErrorCode.connectionTerminated ||
    UniversalBleErrorCode.failed => const ConnectionFailedFailure(),
    _ =>
      duringConnection
          ? const ConnectionFailedFailure()
          : const ScanFailedFailure(),
  };
}
