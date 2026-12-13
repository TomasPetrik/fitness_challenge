sealed class HeartRateFailure implements Exception {
  const HeartRateFailure();
}

final class BluetoothDisabledFailure extends HeartRateFailure {
  const BluetoothDisabledFailure();
}

final class PermissionDeniedFailure extends HeartRateFailure {
  const PermissionDeniedFailure();
}

final class ScanFailedFailure extends HeartRateFailure {
  const ScanFailedFailure();
}

final class DeviceNotFoundFailure extends HeartRateFailure {
  const DeviceNotFoundFailure();
}

final class ConnectionTimeoutFailure extends HeartRateFailure {
  const ConnectionTimeoutFailure();
}

final class ConnectionFailedFailure extends HeartRateFailure {
  const ConnectionFailedFailure();
}

final class MissingHeartRateServiceFailure extends HeartRateFailure {
  const MissingHeartRateServiceFailure();
}

final class NotificationSubscriptionFailure extends HeartRateFailure {
  const NotificationSubscriptionFailure();
}

final class UnexpectedDisconnectionFailure extends HeartRateFailure {
  const UnexpectedDisconnectionFailure();
}

final class UnsupportedDeviceFailure extends HeartRateFailure {
  const UnsupportedDeviceFailure();
}
