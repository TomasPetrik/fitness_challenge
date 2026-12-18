import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final cardioPlanStoreProvider = Provider<CardioPlanStore>((Ref ref) {
  return CardioPlanStore(getApplicationDocumentsDirectory);
});

/// Remembers the three cardio setups, and which one was opened last.
final class CardioPlanStore {
  CardioPlanStore(Future<Directory> Function() directory)
    : _directory = directory,
      _memoryOnly = false;

  /// Keeps [setup] in memory so a test can open a session without the disk.
  CardioPlanStore.memory(CardioSetup setup)
    : _directory = null,
      _memoryOnly = true,
      _held = setup;

  final Future<Directory> Function()? _directory;
  final bool _memoryOnly;
  CardioSetup? _held;

  static const _fileName = 'cardio_plan.json';

  Future<CardioSetup?> load() async {
    if (_memoryOnly) {
      return _held;
    }
    final file = await _file();
    if (file.existsSync()) {
      final CardioSetup? stored = _decode(await file.readAsString());
      if (stored != null) {
        return stored;
      }
    }
    return _legacy();
  }

  Future<void> save(CardioSetup setup) async {
    if (_memoryOnly) {
      _held = setup;
      return;
    }
    try {
      final file = await _file();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(jsonEncode(setup.toJson()), flush: true);
      await temporary.rename(file.path);
    } on FileSystemException {
      // A failed write leaves the session on the setup chosen just now.
    }
  }

  /// Cardio used to be one interval plan in the shared interval file.
  Future<CardioSetup?> _legacy() async {
    final directory = await _directory!();
    final file = File('${directory.path}/interval_plans.json');
    if (!file.existsSync()) {
      return null;
    }
    try {
      final raw = jsonDecode(await file.readAsString());
      if (raw is! Map) {
        return null;
      }
      return CardioSetup.tryParse(raw['cardio']);
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  CardioSetup? _decode(String text) {
    try {
      return CardioSetup.tryParse(jsonDecode(text));
    } on FormatException {
      return null;
    }
  }

  Future<File> _file() async {
    final directory = await _directory!();
    return File('${directory.path}/$_fileName');
  }
}
