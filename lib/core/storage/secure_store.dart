import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  SecureStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _installationKey = 'installation_id';

  Future<String?> readInstallationId() => _storage.read(key: _installationKey);

  Future<void> writeInstallationId(String value) =>
      _storage.write(key: _installationKey, value: value);
}
