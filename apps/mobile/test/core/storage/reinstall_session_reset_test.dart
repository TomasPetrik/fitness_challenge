import 'dart:io';

import 'package:fitness_challenge/core/storage/reinstall_session_reset.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory sandbox;
  late _MemorySecureStore store;

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('reinstall_session');
    store = _MemorySecureStore();
  });

  tearDown(() async {
    if (sandbox.existsSync()) {
      await sandbox.delete(recursive: true);
    }
  });

  ReinstallSessionReset reset({required bool hasLocalInstallData}) {
    return ReinstallSessionReset(
      store: store,
      markerFile: () async => File('${sandbox.path}/install_session'),
      hasLocalInstallData: () async => hasLocalInstallData,
    );
  }

  Future<void> seedSignedInPhone() async {
    await store.writeAccessToken('access');
    await store.writeRefreshToken('refresh');
    await store.writeDeviceToken('device');
    await store.writeInstallationId('install');
  }

  test('a reinstall drops the account and keeps the phone identity', () async {
    await seedSignedInPhone();

    await reset(hasLocalInstallData: false).apply();

    expect(await store.readAccessToken(), isNull);
    expect(await store.readRefreshToken(), isNull);
    expect(await store.readDeviceToken(), 'device');
    expect(await store.readInstallationId(), 'install');
    expect(File('${sandbox.path}/install_session').existsSync(), isTrue);
  });

  test('an upgrade keeps the signed-in account', () async {
    await seedSignedInPhone();

    await reset(hasLocalInstallData: true).apply();

    expect(await store.readAccessToken(), 'access');
    expect(await store.readRefreshToken(), 'refresh');
    expect(File('${sandbox.path}/install_session').existsSync(), isTrue);
  });

  test('a later launch leaves the restored session alone', () async {
    await seedSignedInPhone();
    await File('${sandbox.path}/install_session').writeAsString('1');

    await reset(hasLocalInstallData: false).apply();

    expect(await store.readAccessToken(), 'access');
    expect(await store.readRefreshToken(), 'refresh');
  });

  test('documents files count as a previous install', () async {
    final Directory documents = Directory('${sandbox.path}/documents')
      ..createSync();
    expect(directoryHasEntries(documents), isFalse);

    await File('${documents.path}/account_session.json').writeAsString('{}');
    expect(directoryHasEntries(documents), isTrue);
  });

  test('the install marker itself is not previous app data', () async {
    final Directory support = Directory('${sandbox.path}/support')
      ..createSync();
    await File('${support.path}/install_session').writeAsString('1');

    expect(
      directoryHasEntries(
        support,
        ignoreNames: const <String>{'install_session'},
      ),
      isFalse,
    );
  });
}

class _MemorySecureStore extends SecureStore {
  _MemorySecureStore() : super(storage: const FlutterSecureStorage());

  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> readInstallationId() async => _values['installation_id'];

  @override
  Future<void> writeInstallationId(String value) async {
    _values['installation_id'] = value;
  }

  @override
  Future<String?> readDeviceToken() async => _values['device_token'];

  @override
  Future<void> writeDeviceToken(String value) async {
    _values['device_token'] = value;
  }

  @override
  Future<String?> readAccessToken() async => _values['user_access_token'];

  @override
  Future<void> writeAccessToken(String value) async {
    _values['user_access_token'] = value;
  }

  @override
  Future<String?> readRefreshToken() async => _values['user_refresh_token'];

  @override
  Future<void> writeRefreshToken(String value) async {
    _values['user_refresh_token'] = value;
  }

  @override
  Future<void> clearUserSession() async {
    _values.remove('user_access_token');
    _values.remove('user_refresh_token');
  }
}
