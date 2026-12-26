import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// User tokens live in the app sandbox so uninstall deletes them.
/// iOS Keychain would keep the same tokens after the app is removed.
class UserSessionFileStore {
  UserSessionFileStore(this._directory);

  factory UserSessionFileStore.production() {
    return UserSessionFileStore(getApplicationSupportDirectory);
  }

  final Future<Directory> Function() _directory;

  static const fileName = 'user_session.json';

  Future<String?> readAccessToken() async => (await _read())?.access;

  Future<String?> readRefreshToken() async => (await _read())?.refresh;

  Future<void> writeAccessToken(String value) async {
    final _SessionTokens current = await _read() ?? const _SessionTokens();
    await _write(current.copyWith(access: value));
  }

  Future<void> writeRefreshToken(String value) async {
    final _SessionTokens current = await _read() ?? const _SessionTokens();
    await _write(current.copyWith(refresh: value));
  }

  Future<void> clear() async {
    try {
      final File file = await _file();
      if (file.existsSync()) {
        await file.delete();
      }
    } on Object {
      // A missing file is already empty.
    }
  }

  Future<_SessionTokens?> _read() async {
    try {
      final File file = await _file();
      if (!file.existsSync()) {
        return null;
      }
      final Object? decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return null;
      }
      return _SessionTokens(
        access: decoded['access_token'] is String
            ? decoded['access_token'] as String
            : null,
        refresh: decoded['refresh_token'] is String
            ? decoded['refresh_token'] as String
            : null,
      );
    } on Object {
      return null;
    }
  }

  Future<void> _write(_SessionTokens tokens) async {
    final File file = await _file();
    file.parent.createSync(recursive: true);
    final File temporary = File('${file.path}.tmp');
    temporary.writeAsStringSync(
      jsonEncode(<String, String?>{
        'access_token': tokens.access,
        'refresh_token': tokens.refresh,
      }),
      flush: true,
    );
    // The rename replaces the old file in one step. Deleting it first would let
    // a reader find no file and take a signed-in phone for a guest.
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final Directory directory = await _directory();
    return File('${directory.path}/$fileName');
  }
}

class _SessionTokens {
  const _SessionTokens({this.access, this.refresh});

  final String? access;
  final String? refresh;

  _SessionTokens copyWith({String? access, String? refresh}) {
    return _SessionTokens(
      access: access ?? this.access,
      refresh: refresh ?? this.refresh,
    );
  }
}
