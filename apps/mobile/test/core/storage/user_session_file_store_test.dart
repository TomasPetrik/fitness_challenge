import 'dart:io';

import 'package:fitness_challenge/core/storage/user_session_file_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory sandbox;
  late UserSessionFileStore store;

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('user_session');
    store = UserSessionFileStore(() async => sandbox);
  });

  tearDown(() async {
    if (sandbox.existsSync()) {
      await sandbox.delete(recursive: true);
    }
  });

  test('tokens stay in the sandbox file', () async {
    await store.writeAccessToken('access');
    await store.writeRefreshToken('refresh');

    expect(await store.readAccessToken(), 'access');
    expect(await store.readRefreshToken(), 'refresh');
    expect(
      File('${sandbox.path}/${UserSessionFileStore.fileName}').existsSync(),
      isTrue,
    );
  });

  test('clear removes the sandbox session', () async {
    await store.writeAccessToken('access');
    await store.writeRefreshToken('refresh');

    await store.clear();

    expect(await store.readAccessToken(), isNull);
    expect(await store.readRefreshToken(), isNull);
  });

  test('a missing file is a signed-out phone', () async {
    expect(await store.readAccessToken(), isNull);
    expect(await store.readRefreshToken(), isNull);
  });
}
