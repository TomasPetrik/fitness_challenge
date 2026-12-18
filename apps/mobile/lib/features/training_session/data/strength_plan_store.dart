import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final strengthPlanStoreProvider = Provider<StrengthPlanStore>((Ref ref) {
  return StrengthPlanStore(getApplicationDocumentsDirectory);
});

/// The plan last chosen in setup. History uses it when a strength session
/// was saved before each training kept its own lifts.
final lastStrengthPlanProvider = FutureProvider<StrengthPlan?>((Ref ref) {
  return ref.watch(strengthPlanStoreProvider).load();
});

/// Remembers the last strength lifts, set count, and rests.
final class StrengthPlanStore {
  StrengthPlanStore(Future<Directory> Function() directory)
    : _directory = directory,
      _memoryOnly = false;

  /// Keeps [plan] in memory so a test can open a session without the disk.
  StrengthPlanStore.memory(StrengthPlan plan)
    : _directory = null,
      _memoryOnly = true,
      _held = plan;

  final Future<Directory> Function()? _directory;
  final bool _memoryOnly;
  StrengthPlan? _held;

  static const _fileName = 'strength_plan.json';

  Future<StrengthPlan?> load() async {
    if (_memoryOnly) {
      return _held;
    }
    final file = await _file();
    if (!file.existsSync()) {
      return null;
    }
    try {
      return StrengthPlan.tryParse(jsonDecode(await file.readAsString()));
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> save(StrengthPlan plan) async {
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
