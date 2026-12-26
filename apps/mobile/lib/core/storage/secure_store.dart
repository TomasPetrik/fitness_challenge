import 'package:fitness_challenge/core/storage/user_session_file_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  SecureStore({FlutterSecureStorage? storage, UserSessionFileStore? session})
    : _storage = storage ?? const FlutterSecureStorage(),
      _session = session ?? UserSessionFileStore.production();

  final FlutterSecureStorage _storage;
  final UserSessionFileStore _session;

  Future<void> _sessionTurn = Future<void>.value();

  /// Runs one change of who is signed in at a time.
  ///
  /// A sign-in stores its tokens only after the server has opened the session.
  /// Until then the phone still looks like a guest, so releasing a guest phone
  /// has to wait, or it would end the session that was just opened.
  /// Do not call this again from inside [change].
  Future<T> changeSession<T>(Future<T> Function() change) {
    final Future<T> run = _sessionTurn.then((_) => change());
    _sessionTurn = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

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

  Future<String?> readAccessToken() => _session.readAccessToken();

  Future<void> writeAccessToken(String value) async {
    await _session.writeAccessToken(value);
    await _storage.delete(key: _accessKey);
  }

  Future<String?> readRefreshToken() => _session.readRefreshToken();

  Future<void> writeRefreshToken(String value) async {
    await _session.writeRefreshToken(value);
    await _storage.delete(key: _refreshKey);
  }

  /// Drops the signed-in account. The phone token stays, so device APIs
  /// keep working after the person is a guest again.
  Future<void> clearUserSession() async {
    await _session.clear();
    await purgeLegacyKeychainUserTokens();
  }

  /// Older builds kept user tokens in Keychain. Those items survive uninstall,
  /// so every launch deletes them and the sandbox file is the only session.
  Future<void> purgeLegacyKeychainUserTokens() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
