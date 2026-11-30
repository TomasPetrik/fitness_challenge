import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_failure.dart';
import 'package:fitness_challenge/l10n/app_localizations.dart';

String heartRateFailureText(AppLocalizations l10n, HeartRateFailure failure) {
  return switch (failure) {
    BluetoothDisabledFailure() => l10n.failureBluetoothDisabled,
    PermissionDeniedFailure() => l10n.failurePermissionDenied,
    ScanFailedFailure() => l10n.failureScan,
    DeviceNotFoundFailure() => l10n.failureNotFound,
    ConnectionTimeoutFailure() => l10n.failureTimeout,
    ConnectionFailedFailure() => l10n.failureConnect,
    MissingHeartRateServiceFailure() => l10n.failureNoService,
    NotificationSubscriptionFailure() => l10n.failureNotify,
    UnexpectedDisconnectionFailure() => l10n.failureDisconnected,
    UnsupportedDeviceFailure() => l10n.failureUnsupported,
  };
}
