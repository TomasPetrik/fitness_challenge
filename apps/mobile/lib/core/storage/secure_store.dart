import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  SecureStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _installationKey = 'installation_id';
  static const _deviceTokenKey = 'device_token';
  static const _accessKey = 'user_access_token';
  static const _refreshKey = 'user_refresh_token';

  Future<String?> readInstallationId() => _storage.read(key: _installationKey);

  Future<void> writeInstallationId(String value) =>
      _storage.write(key: _installationKey, value: value);

  Future<String?> readDeviceToken() => _storage.read(key: _deviceTokenKey);

  Future<void> writeDeviceToken(String value) =>
      _storage.write(key: _deviceTokenKey, value: value);

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  Future<void> writeAccessToken(String value) =>
      _storage.write(key: _accessKey, value: value);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> writeRefreshToken(String value) =>
      _storage.write(key: _refreshKey, value: value);

  /// Drops the signed-in account. The phone token stays, so training sync
  /// keeps working after the person is a guest again. A reinstall calls this
  /// too: iOS Keychain would otherwise keep the refresh token.
  Future<void> clearUserSession() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
