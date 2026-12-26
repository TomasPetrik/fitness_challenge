import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
/// Matches [training.TrainingSyncDigest] on the API from the list/get JSON row.
String trainingSyncDigest(Map<String, Object?> row) {
  final Map<String, Object?> copy = Map<String, Object?>.from(row)
    ..remove('sync_digest');
  final List<int> bytes = utf8.encode(_canonicalJson(copy));
  return sha256.convert(bytes).toString();
}

/// API-shaped row for a stored training (same fields the server hashes).
Map<String, Object?> trainingDigestRow(SavedTraining training) {
  final Map<String, Object?> row = <String, Object?>{
    'id': training.id,
    'started_at': training.startedAt.toUtc().toIso8601String(),
    'ended_at': training.endedAt.toUtc().toIso8601String(),
    'deleted_at': training.deletedAt?.toUtc().toIso8601String(),
    'exercise_reps': training.hasExerciseReps
        ? <Object?>[...training.exerciseReps]
        : null,
    'kind': training.kind.name,
    if (training.serverUpdatedAt != null)
      'updated_at': training.serverUpdatedAt!.toUtc().toIso8601String(),
    'samples': <Map<String, Object>>[
      for (final HeartRateMeasurement sample in training.samples)
        <String, Object>{
          't': sample.timestamp.toUtc().toIso8601String(),
          'bpm': sample.bpm,
        },
    ],
  };
  if (training.cardioMode != null && training.cardioMode!.isNotEmpty) {
    row['cardio_mode'] = training.cardioMode;
  }
  if (training.hasExerciseWeights) {
    row['exercise_weights'] = <Object>[...training.exerciseWeights];
  }
  if (training.exerciseSetReps.isNotEmpty) {
    row['exercise_set_reps'] = <Object>[
      for (final List<int?> sets in training.exerciseSetReps) <Object?>[...sets],
    ];
  }
  if (training.hasExerciseMoves) {
    row['exercise_moves'] = <Object>[...training.exerciseMoves];
  }
  if (training.hasEmomCounts) {
    row['emom_counts'] = <Object>[...training.emomCounts];
  }
  if (training.effortSpans.isNotEmpty) {
    row['effort_spans'] = <Map<String, Object>>[
      for (final EffortSpan span in training.effortSpans) span.toJson(),
    ];
  }
  return row;
}

String trainingSyncDigestForSaved(SavedTraining training) {
  return trainingSyncDigest(trainingDigestRow(training));
}

String _canonicalJson(Object? value) {
  if (value == null) {
    return 'null';
  }
  if (value is bool || value is num) {
    return jsonEncode(value);
  }
  if (value is String) {
    return jsonEncode(value);
  }
  if (value is List) {
    final StringBuffer buffer = StringBuffer('[');
    for (var index = 0; index < value.length; index++) {
      if (index > 0) {
        buffer.write(',');
      }
      buffer.write(_canonicalJson(value[index]));
    }
    buffer.write(']');
    return buffer.toString();
  }
  if (value is Map) {
    final List<String> keys = value.keys
        .map((Object? key) => key.toString())
        .toList()
      ..sort();
    final StringBuffer buffer = StringBuffer('{');
    for (var index = 0; index < keys.length; index++) {
      if (index > 0) {
        buffer.write(',');
      }
      buffer.write(jsonEncode(keys[index]));
      buffer.write(':');
      buffer.write(_canonicalJson(value[keys[index]]));
    }
    buffer.write('}');
    return buffer.toString();
  }
  return jsonEncode(value);
}