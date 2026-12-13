import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/installation_id.dart';
import 'package:uuid/uuid.dart';

/// Stable across rebuilds/reinstalls when a hardware/vendor ID is available.
///
/// Same idea as merchant / wow_swift: prefer [MobileDeviceIdentifier], then
/// derive a deterministic UUID so `installation_id` does not change when
/// secure storage is wiped (new package name, reinstall, clear data).
class DeviceInstallation {
  DeviceInstallation({DeviceInfoSource? deviceInfo, SecureStore? secureStore})
    : _deviceInfo = deviceInfo ?? DeviceInfoSource(),
      _secureStore = secureStore ?? SecureStore();

  final DeviceInfoSource _deviceInfo;
  final SecureStore _secureStore;

  Future<String> resolve() async {
    final info = await _deviceInfo.collect();
    return _resolveInstallationId(
      platform: info.platform,
      deviceIdentifier: info.deviceIdentifier,
    );
  }

  Future<String> _resolveInstallationId({
    required String platform,
    required String? deviceIdentifier,
  }) async {
    final derived = stableInstallationId(
      platform: platform,
      deviceIdentifier: deviceIdentifier,
    );
    if (derived != null) {
      final existing = await _secureStore.readInstallationId();
      if (existing != derived) {
        await _secureStore.writeInstallationId(derived);
      }
      return derived;
    }

    var installationId = await _secureStore.readInstallationId();
    if (installationId == null || installationId.isEmpty) {
      installationId = const Uuid().v4();
      await _secureStore.writeInstallationId(installationId);
    }
    return installationId;
  }
}
