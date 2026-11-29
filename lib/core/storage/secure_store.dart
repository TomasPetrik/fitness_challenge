import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  SecureStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _installationKey = 'installation_id';
  static const _deviceTokenKey = 'device_token';

  Future<String?> readInstallationId() => _storage.read(key: _installationKey);

  Future<void> writeInstallationId(String value) =>
      _storage.write(key: _installationKey, value: value);

  Future<String?> readDeviceToken() => _storage.read(key: _deviceTokenKey);

  Future<void> writeDeviceToken(String value) =>
      _storage.write(key: _deviceTokenKey, value: value);
}
