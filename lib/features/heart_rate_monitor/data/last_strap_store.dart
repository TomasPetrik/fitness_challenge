import 'dart:io';

/// Remembers the chest strap that should connect without a manual scan.
abstract interface class LastStrapStore {
  Future<String?> read();

  Future<void> write(String id);

  Future<void> clear();
}

final class FileLastStrapStore implements LastStrapStore {
  FileLastStrapStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'last_strap_id.txt';

  @override
  Future<String?> read() async {
    final file = await _file();
    if (!file.existsSync()) {
      return null;
    }
    final id = (await file.readAsString()).trim();
    if (id.isEmpty) {
      return null;
    }
    return id;
  }

  @override
  Future<void> write(String id) async {
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(id, flush: true);
    await temporary.rename(file.path);
  }

  @override
  Future<void> clear() async {
    final file = await _file();
    if (file.existsSync()) {
      await file.delete();
    }
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}

final class MemoryLastStrapStore implements LastStrapStore {
  MemoryLastStrapStore([this.id]);

  String? id;

  @override
  Future<String?> read() async => id;

  @override
  Future<void> write(String id) async {
    this.id = id;
  }

  @override
  Future<void> clear() async {
    id = null;
  }
}
