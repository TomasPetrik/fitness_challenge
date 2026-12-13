import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/account/domain/account_state.dart';

/// Last account snapshot for launches when the server cannot be read.
class AccountSessionStore {
  AccountSessionStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'account_session.json';

  Future<AccountSession?> read() async {
    try {
      final File file = await _file();
      if (!file.existsSync()) {
        return null;
      }
      return AccountSession.fromJson(jsonDecode(await file.readAsString()));
    } on Object {
      return null;
    }
  }

  Future<void> write(AccountSession session) async {
    final File file = await _file();
    final File temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(session.toJson()), flush: true);
    await temporary.rename(file.path);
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

  Future<File> _file() async {
    final Directory directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}