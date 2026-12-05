import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final entryStoreProvider = Provider<EntryStore>((Ref ref) {
  return EntryStore(getApplicationDocumentsDirectory);
});

/// The small file that remembers the welcome choice and an unfinished sync.
class EntryStore {
  EntryStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'entry_choice.json';

  Future<EntryRecord> load() async {
    try {
      final File file = await _file();
      if (!file.existsSync()) {
        return const EntryRecord();
      }
      return EntryRecord.decode(jsonDecode(await file.readAsString()));
    } on Object {
      return const EntryRecord();
    }
  }

  Future<void> save(EntryRecord record) async {
    final File file = await _file();
    final File temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(record.toJson()), flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final Directory directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
