import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/training_session/domain/speed_fit_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final speedFitPlanStoreProvider = Provider<SpeedFitPlanStore>((Ref ref) {
  return SpeedFitPlanStore(getApplicationDocumentsDirectory);
});

/// Remembers the Speed Fit repetitions set from the training program.
final class SpeedFitPlanStore {
  SpeedFitPlanStore(Future<Directory> Function() directory)
    : _directory = directory;

  /// Keeps [plan] in memory so a test can open a session without the disk.
  SpeedFitPlanStore.memory([SpeedFitPlan? plan])
    : _directory = null,
      _held = plan;

  final Future<Directory> Function()? _directory;
  SpeedFitPlan? _held;

  static const _fileName = 'speed_fit_plan.json';

  Future<SpeedFitPlan?> load() async {
    if (_directory == null) {
      return _held;
    }
    try {
      final File file = await _file();
      if (!file.existsSync()) {
        return null;
      }
      return SpeedFitPlan.tryParse(jsonDecode(await file.readAsString()));
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> save(SpeedFitPlan plan) async {
    if (_directory == null) {
      _held = plan;
      return;
    }
    try {
      final File file = await _file();
      final File temporary = File('${file.path}.tmp');
      await temporary.writeAsString(jsonEncode(plan.toJson()), flush: true);
      await temporary.rename(file.path);
    } on FileSystemException {
      // A failed write leaves the previous repetitions.
    }
  }

  Future<File> _file() async {
    final Directory directory = await _directory!();
    return File('${directory.path}/$_fileName');
  }
}
