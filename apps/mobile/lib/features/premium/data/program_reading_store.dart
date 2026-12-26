import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/premium/domain/program_reading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final programReadingStoreProvider = Provider<ProgramReadingStore>((Ref ref) {
  return ProgramReadingStore(getApplicationDocumentsDirectory);
});

/// Remembers on this phone what was read, for every program by its product id.
final class ProgramReadingStore {
  ProgramReadingStore(Future<Directory> Function() directory)
    : _directory = directory;

  /// Keeps the answer in memory so a widget test runs without the disk.
  ProgramReadingStore.memory([this._held = const <String, ProgramReading>{}])
    : _directory = null;

  final Future<Directory> Function()? _directory;
  Map<String, ProgramReading> _held = const <String, ProgramReading>{};

  /// Writes run one after another: all of them use the same temporary file.
  Future<void> _pending = Future<void>.value();
  bool _saveQueued = false;

  static const _fileName = 'program_reading.json';

  Future<Map<String, ProgramReading>> load() async {
    final Future<Directory> Function()? directory = _directory;
    if (directory == null) {
      return _held;
    }
    await _pending;
    try {
      final File file = await _file(directory);
      if (!file.existsSync()) {
        return const <String, ProgramReading>{};
      }
      final Object? body = jsonDecode(await file.readAsString());
      return <String, ProgramReading>{
        if (body is Map)
          for (final MapEntry<Object?, Object?> entry in body.entries)
            if ((entry.key, ProgramReading.tryParse(entry.value)) case (
              final String productId,
              final ProgramReading reading,
            ))
              productId: reading,
      };
    } on FormatException {
      return const <String, ProgramReading>{};
    } on FileSystemException {
      return const <String, ProgramReading>{};
    }
  }

  Future<void> save(Map<String, ProgramReading> programs) {
    _held = programs;
    if (_saveQueued) {
      // Paging fast calls this often, and the waiting write takes the latest.
      return _pending;
    }
    _saveQueued = true;
    return _enqueue((File file) async {
      _saveQueued = false;
      final File temporary = File('${file.path}.tmp');
      await temporary.writeAsString(
        jsonEncode(<String, Object?>{
          for (final MapEntry<String, ProgramReading> entry in _held.entries)
            entry.key: entry.value.toJson(),
        }),
        flush: true,
      );
      await temporary.rename(file.path);
    });
  }

  Future<void> delete() {
    _held = const <String, ProgramReading>{};
    return _enqueue((File file) async {
      if (file.existsSync()) {
        await file.delete();
      }
    });
  }

  Future<void> _enqueue(Future<void> Function(File file) change) {
    final Future<Directory> Function()? directory = _directory;
    if (directory == null) {
      _saveQueued = false;
      return Future<void>.value();
    }
    return _pending = _pending.then((_) async {
      try {
        await change(await _file(directory));
      } on FileSystemException {
        _saveQueued = false;
        // The marks stay in memory until the app is closed.
      }
    });
  }

  Future<File> _file(Future<Directory> Function() directory) async {
    return File('${(await directory()).path}/$_fileName');
  }
}
