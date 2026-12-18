import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final intervalPlanStoreProvider = Provider<IntervalPlanStore>((Ref ref) {
  return IntervalPlanStore(getApplicationDocumentsDirectory);
});

/// Remembers the last work, rest, and rounds for each interval training.
final class IntervalPlanStore {
  IntervalPlanStore(Future<Directory> Function() directory)
    : _directory = directory;

  /// Keeps [plans] in memory so a test can open a session without the disk.
  IntervalPlanStore.memory(Map<TrainingKind, IntervalPlan> plans)
    : _directory = null,
      _memory = Map<TrainingKind, IntervalPlan>.from(plans);

  final Future<Directory> Function()? _directory;
  Map<TrainingKind, IntervalPlan>? _memory;

  static const _fileName = 'interval_plans.json';

  Future<IntervalPlan?> load(TrainingKind kind) async {
    final Map<TrainingKind, IntervalPlan>? memory = _memory;
    if (memory != null) {
      return memory[kind];
    }
    final plans = await _read();
    return plans[kind.name];
  }

  /// Gold, Silver, and Bronze. Cardio lives in its own file.
  Future<Map<TrainingKind, IntervalPlan>> loadAll() async {
    final Map<TrainingKind, IntervalPlan>? memory = _memory;
    if (memory != null) {
      return <TrainingKind, IntervalPlan>{
        for (final TrainingKind kind in const <TrainingKind>[
          TrainingKind.gold,
          TrainingKind.silver,
          TrainingKind.bronze,
        ])
          if (memory[kind] case final IntervalPlan plan) kind: plan,
      };
    }
    final stored = await _read();
    final plans = <TrainingKind, IntervalPlan>{};
    for (final TrainingKind kind in const <TrainingKind>[
      TrainingKind.gold,
      TrainingKind.silver,
      TrainingKind.bronze,
    ]) {
      final IntervalPlan? plan = stored[kind.name];
      if (plan != null) {
        plans[kind] = plan;
      }
    }
    return plans;
  }

  Future<void> save(TrainingKind kind, IntervalPlan plan) async {
    final Map<TrainingKind, IntervalPlan>? memory = _memory;
    if (memory != null) {
      memory[kind] = plan;
      return;
    }
    try {
      final plans = await _read();
      plans[kind.name] = plan;
      final file = await _file();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(
        jsonEncode(<String, Object?>{
          for (final entry in plans.entries) entry.key: entry.value.toJson(),
        }),
        flush: true,
      );
      await temporary.rename(file.path);
    } on FileSystemException {
      // A failed write leaves the session on the plan chosen just now.
    }
  }

  Future<Map<String, IntervalPlan>> _read() async {
    final file = await _file();
    if (!file.existsSync()) {
      return <String, IntervalPlan>{};
    }
    try {
      final raw = jsonDecode(await file.readAsString());
      if (raw is! Map) {
        return <String, IntervalPlan>{};
      }
      final plans = <String, IntervalPlan>{};
      for (final entry in raw.entries) {
        final plan = IntervalPlan.tryParse(entry.value);
        if (entry.key is String && plan != null) {
          plans[entry.key as String] = plan;
        }
      }
      return plans;
    } on FormatException {
      return <String, IntervalPlan>{};
    } on FileSystemException {
      return <String, IntervalPlan>{};
    }
  }

  Future<File> _file() async {
    final directory = await _directory!();
    return File('${directory.path}/$_fileName');
  }
}
