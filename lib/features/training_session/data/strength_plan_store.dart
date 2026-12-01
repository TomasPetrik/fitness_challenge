import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final strengthPlanStoreProvider = Provider<StrengthPlanStore>((Ref ref) {
  return StrengthPlanStore(getApplicationDocumentsDirectory);
});

/// Remembers the last strength lifts, set count, and rests.
final class StrengthPlanStore {
  StrengthPlanStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'strength_plan.json';

  Future<StrengthPlan?> load() async {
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
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
