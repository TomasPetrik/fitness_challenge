import 'dart:convert';

import 'package:fitness_challenge/features/backend/data/training_payload.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/history/data/training_wire.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:flutter/foundation.dart';

/// Skips isolate spawn for tiny lists (startup cost dominates).
const int _historyIsolateMinTrainings = 6;

/// Plans account vs phone history off the UI isolate when the payload is large.
Future<HistoryPlan> planHistoryInBackground({
  required List<SavedTraining> local,
  required List<SavedTraining> remote,
}) async {
  if (local.length + remote.length < _historyIsolateMinTrainings) {
    return planHistory(local: local, remote: remote);
  }
  final HistoryPlanWire wire = await compute(
    _planHistoryIsolate,
    (
      <Map<String, Object?>>[
        for (final SavedTraining training in local) trainingWireEncode(training),
      ],
      <Map<String, Object?>>[
        for (final SavedTraining training in remote)
          trainingWireEncode(training),
      ],
    ),
  );
  return wire.toHistoryPlan();
}

/// Parses paginated API training list responses off the UI isolate.
Future<List<SavedTraining>> parseTrainingPagesInBackground(
  List<Map<String, Object?>> pages,
) async {
  if (pages.isEmpty) {
    return const <SavedTraining>[];
  }
  final int rawCount = pages.fold<int>(
    0,
    (int sum, Map<String, Object?> page) =>
        sum + _trainingsListLength(page['trainings']),
  );
  if (rawCount < _historyIsolateMinTrainings) {
    return <SavedTraining>[
      for (final Map<String, Object?> page in pages)
        ...trainingsFromResponse(page),
    ];
  }
  final List<Map<String, Object?>> wire = await compute(
    _parseTrainingPagesIsolate,
    pages,
  );
  return trainingsFromWireMaps(wire);
}

/// Decodes `training_history.json` off the UI isolate.
Future<List<SavedTraining>> parseLocalHistoryFileInBackground(String jsonText) async {
  if (jsonText.length < 4096) {
    return _parseLocalHistoryJson(jsonText);
  }
  final List<Map<String, Object?>> wire = await compute(
    _parseLocalHistoryFileIsolate,
    jsonText,
  );
  return trainingsFromWireMaps(wire);
}

int _trainingsListLength(Object? raw) {
  if (raw is List) {
    return raw.length;
  }
  return 0;
}

List<SavedTraining> _parseLocalHistoryJson(String jsonText) {
  final Object? decoded = jsonDecode(jsonText);
  if (decoded is! List<dynamic>) {
    return const <SavedTraining>[];
  }
  return <SavedTraining>[
    for (final Object? item in decoded)
      if (item is Map) trainingWireDecode(Map<String, Object?>.from(item)),
  ];
}

// --- Isolate entry points (top-level) ---

final class HistoryPlanWire {
  const HistoryPlanWire({
    required this.phone,
    required this.accountOnly,
    required this.phoneOnly,
    required this.shared,
    required this.accountSessions,
  });

  final List<Map<String, Object?>> phone;
  final List<Map<String, Object?>> accountOnly;
  final List<Map<String, Object?>> phoneOnly;
  final List<Map<String, Object?>> shared;
  final List<Map<String, Object?>> accountSessions;

  factory HistoryPlanWire.fromPlan(HistoryPlan plan) {
    return HistoryPlanWire(
      phone: _encodeList(plan.phone),
      accountOnly: _encodeList(plan.accountOnly),
      phoneOnly: _encodeList(plan.phoneOnly),
      shared: _encodeList(plan.shared),
      accountSessions: _encodeList(plan.accountSessions),
    );
  }

  HistoryPlan toHistoryPlan() {
    return HistoryPlan(
      phone: trainingsFromWireMaps(phone),
      accountOnly: trainingsFromWireMaps(accountOnly),
      phoneOnly: trainingsFromWireMaps(phoneOnly),
      shared: trainingsFromWireMaps(shared),
      accountSessions: trainingsFromWireMaps(accountSessions),
    );
  }

  static List<Map<String, Object?>> _encodeList(List<SavedTraining> rows) {
    return <Map<String, Object?>>[
      for (final SavedTraining training in rows) trainingWireEncode(training),
    ];
  }
}

HistoryPlanWire _planHistoryIsolate(
  (List<Map<String, Object?>> local, List<Map<String, Object?>> remote) input,
) {
  final List<SavedTraining> local = trainingsFromWireMaps(input.$1);
  final List<SavedTraining> remote = trainingsFromWireMaps(input.$2);
  return HistoryPlanWire.fromPlan(
    planHistory(local: local, remote: remote),
  );
}

List<Map<String, Object?>> _parseTrainingPagesIsolate(
  List<Map<String, Object?>> pages,
) {
  final List<Map<String, Object?>> wire = <Map<String, Object?>>[];
  for (final Map<String, Object?> page in pages) {
    for (final SavedTraining training in trainingsFromResponse(page)) {
      wire.add(trainingWireEncode(training));
    }
  }
  return wire;
}

List<Map<String, Object?>> _parseLocalHistoryFileIsolate(String jsonText) {
  final List<SavedTraining> rows = _parseLocalHistoryJson(jsonText);
  return <Map<String, Object?>>[
    for (final SavedTraining training in rows) trainingWireEncode(training),
  ];
}