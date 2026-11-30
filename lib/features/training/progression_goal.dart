import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final progressionGoalStoreProvider = Provider<ProgressionGoalStore>((Ref ref) {
  return ProgressionGoalStore(getApplicationDocumentsDirectory);
});

final progressionGoalProvider =
    NotifierProvider<ProgressionGoalController, TrainingStandard>(
      ProgressionGoalController.new,
    );

/// The standard chosen in onboarding. EMOM trains its six exercises.
class ProgressionGoalController extends Notifier<TrainingStandard> {
  @override
  TrainingStandard build() {
    unawaited(_restore());
    return TrainingStandard.gold;
  }

  Future<void> _restore() async {
    final stored = await ref.read(progressionGoalStoreProvider).load();
    if (!ref.mounted) {
      return;
    }
    state = stored;
  }

  Future<void> setGoal(TrainingStandard goal) async {
    state = goal;
    await ref.read(progressionGoalStoreProvider).save(goal);
  }
}

final class ProgressionGoalStore {
  ProgressionGoalStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'progression_goal.json';

  Future<TrainingStandard> load() async {
    final file = await _file();
    if (!file.existsSync()) {
      return TrainingStandard.gold;
    }
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return TrainingStandard.gold;
      }
      return TrainingStandardLabel.parse(decoded['standard']);
    } on FormatException {
      return TrainingStandard.gold;
    }
  }

  Future<void> save(TrainingStandard goal) async {
    final file = await _file();
    final payload = jsonEncode(<String, String>{'standard': goal.name});
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(payload, flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
