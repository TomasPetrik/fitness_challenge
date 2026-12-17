import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/entry/data/entry_history_compute.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('planHistoryInBackground matches planHistory for large lists', () async {
    final List<SavedTraining> local = <SavedTraining>[
      for (var index = 0; index < 8; index++)
        _training('local-$index', started: index),
    ];
    final List<SavedTraining> remote = <SavedTraining>[
      for (var index = 0; index < 8; index++)
        _training('remote-$index', started: index + 100),
    ];
    final HistoryPlan direct = planHistory(local: local, remote: remote);
    final HistoryPlan background = await planHistoryInBackground(
      local: local,
      remote: remote,
    );
    expect(background.ask, direct.ask);
    expect(background.phoneOnly.map((SavedTraining t) => t.id).toList(),
        direct.phoneOnly.map((SavedTraining t) => t.id).toList());
    expect(background.accountOnly.map((SavedTraining t) => t.id).toList(),
        direct.accountOnly.map((SavedTraining t) => t.id).toList());
    expect(background.accountSessions.map((SavedTraining t) => t.id).toList(),
        direct.accountSessions.map((SavedTraining t) => t.id).toList());
  });
}

SavedTraining _training(String id, {required int started}) {
  return SavedTraining(
    id: id,
    startedAt: DateTime.utc(2026, 1, 1, 0, started),
    endedAt: DateTime.utc(2026, 1, 1, 1, started),
    kind: TrainingKind.gold,
    samples: const <HeartRateMeasurement>[],
  );
}