import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final programInputsStoreProvider = Provider<ProgramInputsStore>((Ref ref) {
  return ProgramInputsStore(getApplicationDocumentsDirectory);
});

/// The saved inputs, or null when nothing was typed yet.
final storedProgramInputsProvider = FutureProvider<ProgramInputs?>((Ref ref) {
  return ref.watch(programInputsStoreProvider).load();
});

/// Remembers what was typed into the plan calculator.
final class ProgramInputsStore {
  ProgramInputsStore(Future<Directory> Function() directory)
    : _directory = directory;

  /// Keeps the inputs in memory so a widget test runs without the disk.
  ProgramInputsStore.memory([this._held]) : _directory = null;

  final Future<Directory> Function()? _directory;
  ProgramInputs? _held;

  /// Writes run one after another: every keystroke saves, and all of them use
  /// the same temporary file.
  Future<void> _pending = Future<void>.value();

  static const _fileName = 'training_program_inputs.json';

  Future<ProgramInputs?> load() async {
    final Future<Directory> Function()? directory = _directory;
    if (directory == null) {
      return _held;
    }
    // A value typed just now belongs to the answer.
    await _pending;
    try {
      final File file = await _file(directory);
      if (!file.existsSync()) {
        return null;
      }
      return ProgramInputs.tryParse(jsonDecode(await file.readAsString()));
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> save(ProgramInputs inputs) {
    _held = inputs;
    return _enqueue((File file) async {
      final File temporary = File('${file.path}.tmp');
      await temporary.writeAsString(jsonEncode(inputs.toJson()), flush: true);
      await temporary.rename(file.path);
    });
  }

  Future<void> delete() {
    _held = null;
    return _enqueue((File file) async {
      if (file.existsSync()) {
        await file.delete();
      }
    });
  }

  Future<void> _enqueue(Future<void> Function(File file) change) {
    final Future<Directory> Function()? directory = _directory;
    if (directory == null) {
      return Future<void>.value();
    }
    return _pending = _pending.then((_) async {
      try {
        await change(await _file(directory));
      } on FileSystemException {
        // The calculator keeps working with the values in memory.
      }
    });
  }

  Future<File> _file(Future<Directory> Function() directory) async {
    return File('${(await directory()).path}/$_fileName');
  }
}
