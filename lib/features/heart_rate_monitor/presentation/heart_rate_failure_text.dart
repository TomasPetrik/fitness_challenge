import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';

String heartRateFailureText(HeartRateFailure failure) {
  return switch (failure) {
    BluetoothDisabledFailure() => 'Bluetooth is off.',
    PermissionDeniedFailure() => 'Bluetooth permission was denied.',
    ScanFailedFailure() => 'Scanning for a chest strap failed.',
    DeviceNotFoundFailure() => 'That chest strap is no longer available.',
    ConnectionTimeoutFailure() => 'The chest strap did not connect in time.',
    ConnectionFailedFailure() => 'The chest strap could not be connected.',
    MissingHeartRateServiceFailure() =>
      'This device does not provide a heart rate.',
    NotificationSubscriptionFailure() =>
      'The chest strap did not start sending heart rate.',
    UnexpectedDisconnectionFailure() => 'The chest strap disconnected.',
    UnsupportedDeviceFailure() => 'This phone cannot use Bluetooth Low Energy.',
  };
}
