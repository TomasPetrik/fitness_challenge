import 'dart:io';

import 'package:fitness_challenge/features/access/domain/access_mode.dart';

class AccessModeStore {
  AccessModeStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'access_mode.txt';

  Future<AccessForce?> read() async {
    final file = await _file();
    if (!file.existsSync()) {
      return null;
    }
    final raw = (await file.readAsString()).trim();
    return switch (raw) {
      'free' => AccessForce.free,
      'premium' => AccessForce.premium,
      'none' => AccessForce.none,
      _ => null,
    };
  }

  Future<void> write(AccessForce force) async {
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(force.name, flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
