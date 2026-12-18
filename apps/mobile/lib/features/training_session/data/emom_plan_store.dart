import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final emomPlanStoreProvider = Provider<EmomPlanStore>((Ref ref) {
  return EmomPlanStore(getApplicationDocumentsDirectory);
});

/// The plan last chosen in setup. Detail uses it when an older EMOM
/// was saved before each session kept its own minute counts.
final lastEmomPlanProvider = FutureProvider<EmomPlan?>((Ref ref) {
  return ref.watch(emomPlanStoreProvider).load();
});

/// Remembers the last EMOM standard, order, counts, and break.
final class EmomPlanStore {
  EmomPlanStore(Future<Directory> Function() directory)
    : _directory = directory,
      _memoryOnly = false;

  /// Keeps [plan] in memory so a test can open a session without the disk.
  EmomPlanStore.memory(EmomPlan plan)
    : _directory = null,
      _memoryOnly = true,
      _held = plan;

  final Future<Directory> Function()? _directory;
  final bool _memoryOnly;
  EmomPlan? _held;

  static const _fileName = 'emom_plan.json';

  Future<EmomPlan?> load() async {
    if (_memoryOnly) {
      return _held;
    }
    final file = await _file();
    if (!file.existsSync()) {
      return null;
    }
    try {
      return EmomPlan.tryParse(jsonDecode(await file.readAsString()));
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> save(EmomPlan plan) async {
    if (_memoryOnly) {
      _held = plan;
      return;
    }
    try {
      final file = await _file();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(jsonEncode(plan.toJson()), flush: true);
      await temporary.rename(file.path);
    } on FileSystemException {
      // A failed write leaves the session on the plan chosen just now.
    }
  }

  Future<File> _file() async {
    final directory = await _directory!();
    return File('${directory.path}/$_fileName');
  }
}
