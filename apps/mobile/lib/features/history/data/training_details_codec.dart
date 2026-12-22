import 'dart:convert';

import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';

/// JSON stored in `training_details.exercises_json`.
///
/// Empty work is stored as null. A weight that was left blank stays an empty
/// string inside the list.
String? encodeExercises(SavedTraining training) {
  final Map<String, Object> body = <String, Object>{
    if (training.hasExerciseReps)
      'exerciseReps': <Object?>[...training.exerciseReps],
    if (training.hasExerciseWeights)
      'exerciseWeights': <Object>[...training.exerciseWeights],
    if (training.exerciseSetReps.isNotEmpty)
      'exerciseSetReps': <Object>[
        for (final List<int?> sets in training.exerciseSetReps)
          <Object?>[...sets],
      ],
    if (training.hasEmomCounts) 'emomCounts': <int>[...training.emomCounts],
    if (training.hasExerciseMoves)
      'exerciseMoves': <String>[...training.exerciseMoves],
  };
  if (body.isEmpty) {
    return null;
  }
  return jsonEncode(body);
}

/// JSON stored in `training_details.effort_spans_json`.
String? encodeEffortSpans(SavedTraining training) {
  if (training.effortSpans.isEmpty) {
    return null;
  }
  return jsonEncode(<Map<String, Object>>[
    for (final EffortSpan span in training.effortSpans) span.toJson(),
  ]);
}

final class DecodedExercises {
  const DecodedExercises({
    required this.exerciseReps,
    required this.exerciseWeights,
    required this.exerciseSetReps,
    required this.emomCounts,
    required this.exerciseMoves,
  });

  final List<int?> exerciseReps;
  final List<String> exerciseWeights;
  final List<List<int?>> exerciseSetReps;
  final List<int> emomCounts;
  final List<String> exerciseMoves;
}

DecodedExercises decodeExercises(String? raw) {
  if (raw == null || raw.isEmpty) {
    return const DecodedExercises(
      exerciseReps: <int?>[],
      exerciseWeights: <String>[],
      exerciseSetReps: <List<int?>>[],
      emomCounts: <int>[],
      exerciseMoves: <String>[],
    );
  }
  final Object? decoded = jsonDecode(raw);
  if (decoded is! Map) {
    return const DecodedExercises(
      exerciseReps: <int?>[],
      exerciseWeights: <String>[],
      exerciseSetReps: <List<int?>>[],
      emomCounts: <int>[],
      exerciseMoves: <String>[],
    );
  }
  final Map<String, dynamic> json = Map<String, dynamic>.from(decoded);
  return DecodedExercises(
    exerciseReps: _reps(json['exerciseReps']),
    exerciseWeights: _weights(json['exerciseWeights']),
    exerciseSetReps: _setReps(json['exerciseSetReps']),
    emomCounts: _counts(json['emomCounts']),
    exerciseMoves: _moves(json['exerciseMoves']),
  );
}

List<EffortSpan> decodeEffortSpans(String? raw) {
  if (raw == null || raw.isEmpty) {
    return const <EffortSpan>[];
  }
  final Object? decoded = jsonDecode(raw);
  if (decoded is! List) {
    return const <EffortSpan>[];
  }
  return <EffortSpan>[
    for (final Object? item in decoded)
      if (EffortSpan.tryParse(item) case final EffortSpan span) span,
  ];
}

List<List<int?>> _setReps(Object? raw) {
  if (raw is! List) {
    return const <List<int?>>[];
  }
  return <List<int?>>[
    for (final Object? row in raw)
      if (row is List)
        <int?>[
          for (final Object? item in row)
            if (item is int) item else null,
        ]
      else
        const <int?>[],
  ];
}

List<String> _weights(Object? raw) {
  if (raw is! List) {
    return const <String>[];
  }
  return <String>[
    for (final Object? item in raw)
      if (item is String) item else '',
  ];
}

List<int> _counts(Object? raw) {
  if (raw is! List) {
    return const <int>[];
  }
  return <int>[
    for (final Object? item in raw)
      if (item is int && item > 0) item,
  ];
}

List<String> _moves(Object? raw) {
  if (raw is! List) {
    return const <String>[];
  }
  return <String>[
    for (final Object? item in raw)
      if (item is String && item.isNotEmpty) item,
  ];
}

List<int?> _reps(Object? raw) {
  if (raw is! List) {
    return const <int?>[];
  }
  return <int?>[
    for (final Object? item in raw)
      if (item is int) item else null,
  ];
}
