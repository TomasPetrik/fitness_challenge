import 'dart:io';

import 'package:fitness_challenge/features/access/domain/access_mode.dart';

class AccessModeStore {
  AccessModeStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'access_mode.txt';

  Future<AccessMode?> read() async {
    final file = await _file();
    if (!file.existsSync()) {
      return null;
    }
    final raw = (await file.readAsString()).trim();
    if (raw.isEmpty) {
      return null;
    }
    return accessModeFromJson(raw);
  }

  Future<void> write(AccessMode mode) async {
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(mode.name, flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
