import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final speedFitIntroStoreProvider = Provider<SpeedFitIntroStore>((Ref ref) {
  return SpeedFitIntroStore(getApplicationDocumentsDirectory);
});

/// Remembers that the Speed Fit course map already opened on its own.
final class SpeedFitIntroStore {
  SpeedFitIntroStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'speed_fit_intro_seen.txt';

  Future<bool> hasSeen() async {
    try {
      final file = await _file();
      return file.existsSync();
    } on FileSystemException {
      return false;
    }
  }

  Future<void> markSeen() async {
    try {
      final file = await _file();
      if (file.existsSync()) {
        return;
      }
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString('1', flush: true);
      await temporary.rename(file.path);
    } on FileSystemException {
      // The intro can appear once more if the flag could not be saved.
    }
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
