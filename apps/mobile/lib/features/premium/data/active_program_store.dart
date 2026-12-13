import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final activeProgramStoreProvider = Provider<ActiveProgramStore>((Ref ref) {
  return ActiveProgramStore(getApplicationDocumentsDirectory);
});

/// Which purchased training plan drives the app schedule (local until API exists).
class ActiveProgramStore {
  ActiveProgramStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'active_program_id.txt';

  Future<String?> read() async {
    try {
      final File file = await _file();
      if (!file.existsSync()) {
        return null;
      }
      final String id = (await file.readAsString()).trim();
      return id.isEmpty ? null : id;
    } on Object {
      return null;
    }
  }

  Future<void> write(String? productId) async {
    final File file = await _file();
    if (productId == null || productId.trim().isEmpty) {
      if (file.existsSync()) {
        await file.delete();
      }
      return;
    }
    final File temporary = File('${file.path}.tmp');
    await temporary.writeAsString(productId.trim(), flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final Directory directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}