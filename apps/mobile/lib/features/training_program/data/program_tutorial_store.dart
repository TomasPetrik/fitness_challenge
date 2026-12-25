import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final programTutorialStoreProvider = Provider<ProgramTutorialStore>((Ref ref) {
  return ProgramTutorialStore(getApplicationDocumentsDirectory);
});

/// Remembers on this phone that the tutorial of the training days was played.
final class ProgramTutorialStore {
  ProgramTutorialStore(Future<Directory> Function() directory)
    : _directory = directory;

  /// Keeps the answer in memory so a widget test runs without the disk.
  ProgramTutorialStore.memory({bool wasSeen = true})
    : _directory = null,
      _held = wasSeen;

  final Future<Directory> Function()? _directory;
  bool _held = false;

  static const _fileName = 'training_program_tutorial_seen';

  Future<bool> wasSeen() async {
    return _held || (_directory != null && (await _file()).existsSync());
  }

  Future<void> markSeen() async {
    _held = true;
    if (_directory == null) {
      return;
    }
    try {
      await (await _file()).create();
    } on FileSystemException {
      // The tutorial plays once more after the next start.
    }
  }

  Future<File> _file() async {
    final Directory directory = await _directory!();
    return File('${directory.path}/$_fileName');
  }
}
