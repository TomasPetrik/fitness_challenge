import 'dart:io';

import 'package:fitness_challenge/core/storage/user_session_file_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uninstall removes the sandbox session file', () async {
    final Directory sandbox = await Directory.systemTemp.createTemp(
      'reinstall_session',
    );
    addTearDown(() async {
      if (sandbox.existsSync()) {
        await sandbox.delete(recursive: true);
      }
    });
    final UserSessionFileStore store = UserSessionFileStore(
      () async => sandbox,
    );
    await store.writeAccessToken('access');
    await store.writeRefreshToken('refresh');

    await sandbox.delete(recursive: true);
    await sandbox.create();

    expect(await store.readAccessToken(), isNull);
    expect(await store.readRefreshToken(), isNull);
  });
}
