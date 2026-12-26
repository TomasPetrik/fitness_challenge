import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final programTutorialStoreProvider = Provider<ProgramTutorialStore>((Ref ref) {
  return ProgramTutorialStore(
    getApplicationDocumentsDirectory,
    fileName: 'training_program_tutorial_seen',
  );
});

/// For the tutorial on Home, which is played apart from the training days.
final homeTutorialStoreProvider = Provider<ProgramTutorialStore>((Ref ref) {
  return ProgramTutorialStore(
    getApplicationDocumentsDirectory,
    fileName: 'home_program_tutorial_seen',
  );
});

/// Remembers on this phone that one tutorial was played.
final class ProgramTutorialStore {
  ProgramTutorialStore(
    Future<Directory> Function() directory, {
    required String fileName,
  }) : _directory = directory,
       _fileName = fileName;

  /// Keeps the answer in memory so a widget test runs without the disk.
  ProgramTutorialStore.memory({bool wasSeen = true})
    : _directory = null,
      _fileName = '',
      _held = wasSeen;

  final Future<Directory> Function()? _directory;
  final String _fileName;
  bool _held = false;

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
