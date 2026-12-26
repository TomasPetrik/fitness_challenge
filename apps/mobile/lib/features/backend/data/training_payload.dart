import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

Map<String, Object> trainingPayload(SavedTraining training) {
  return <String, Object>{
    'id': training.id,
    'started_at': training.startedAt.toUtc().toIso8601String(),
    'ended_at': training.endedAt.toUtc().toIso8601String(),
    if (training.serverUpdatedAt != null)
      'base_updated_at': training.serverUpdatedAt!.toUtc().toIso8601String(),
    'kind': training.kind.name,
    if (training.cardioMode != null) 'cardio_mode': training.cardioMode!,
    'samples': <Map<String, Object>>[
      for (final sample in training.samples)
        <String, Object>{
          't': sample.timestamp.toUtc().toIso8601String(),
          'bpm': sample.bpm,
        },
    ],
    if (training.hasExerciseReps)
      'exercise_reps': <Object?>[...training.exerciseReps],
    if (training.hasExerciseWeights)
      'exercise_weights': <Object>[...training.exerciseWeights],
    if (training.exerciseSetReps.isNotEmpty)
      'exercise_set_reps': <Object>[
        for (final sets in training.exerciseSetReps) <Object?>[...sets],
      ],
    if (training.hasExerciseMoves)
      'exercise_moves': <Object>[...training.exerciseMoves],
    if (training.hasEmomCounts) 'emom_counts': <Object>[...training.emomCounts],
    if (training.effortSpans.isNotEmpty)
      'effort_spans': <Map<String, Object>>[
        for (final EffortSpan span in training.effortSpans)
          <String, Object>{
            'phase': span.phase.name,
            'exercise': span.exercise,
            'round': span.round,
            'started_at': span.startedAt.toUtc().toIso8601String(),
            'ended_at': span.endedAt.toUtc().toIso8601String(),
            'prescribed_seconds': span.prescribedSeconds,
          },
      ],
    if (training.isDeleted) 'deleted': true,
  };
}

List<SavedTraining> trainingsFromResponse(Map<String, Object?> response) {
  final Object? raw = response['trainings'];
  if (raw is! List) {
    return const <SavedTraining>[];
  }
  return <SavedTraining>[
    for (final Object? item in raw)
      if (item is Map)
        if (trainingFromApi(Map<String, Object?>.from(item))
            case final SavedTraining training)
          training,
  ];
}

SavedTraining? trainingFromApi(Map<String, Object?> json) {
  final id = json['id'];
  final started = json['started_at'];
  final ended = json['ended_at'];
  if (id is! String || started is! String || ended is! String) {
    return null;
  }
  final samples = <HeartRateMeasurement>[];
  final rawSamples = json['samples'];
  if (rawSamples is List) {
    for (final item in rawSamples) {
      if (item is! Map) {
        continue;
      }
      final sample = Map<String, Object?>.from(item);
      final at = sample['t'];
      final bpm = sample['bpm'];
      if (at is! String || bpm is! int) {
        continue;
      }
      samples.add(
        HeartRateMeasurement(bpm: bpm, timestamp: DateTime.parse(at)),
      );
    }
  }
  DateTime? deletedAt;
  final rawDeleted = json['deleted_at'];
  if (rawDeleted is String && rawDeleted.isNotEmpty) {
    deletedAt = DateTime.parse(rawDeleted);
  }
  final weights = _texts(json['exercise_weights']);
  final setReps = _setReps(json['exercise_set_reps']);
  final moves = _texts(json['exercise_moves']);
  DateTime? serverUpdatedAt;
  final rawUpdated = json['updated_at'];
  if (rawUpdated is String && rawUpdated.isNotEmpty) {
    serverUpdatedAt = DateTime.parse(rawUpdated).toUtc();
  }
  return SavedTraining(
    id: id,
    startedAt: DateTime.parse(started),
    endedAt: DateTime.parse(ended),
    deletedAt: deletedAt,
    exerciseReps: _reps(json['exercise_reps']),
    exerciseWeights: weights,
    exerciseSetReps: setReps,
    emomCounts: _counts(json['emom_counts']),
    exerciseMoves: moves,
    effortSpans: _spans(json['effort_spans']),
    kind: TrainingKindLabel.parseStored(
      json['kind'],
      weights: weights,
      setReps: setReps,
      moves: moves,
    ),
    cardioMode: json['cardio_mode'] is String
        ? json['cardio_mode'] as String
        : null,
    samples: List<HeartRateMeasurement>.unmodifiable(samples),
    serverUpdatedAt: serverUpdatedAt,
  );
}

List<List<int?>> _setReps(Object? raw) {
  if (raw is! List) {
    return const <List<int?>>[];
  }
  return <List<int?>>[
    for (final row in raw)
      if (row is List)
        <int?>[
          for (final item in row)
            if (item is int) item else null,
        ]
      else
        const <int?>[],
  ];
}

List<int> _counts(Object? raw) {
  if (raw is! List) {
    return const <int>[];
  }
  return <int>[
    for (final item in raw)
      if (item is int) item else 0,
  ];
}

/// Texts by position. An unreadable one keeps its place.
List<String> _texts(Object? raw) {
  if (raw is! List) {
    return const <String>[];
  }
  return <String>[
    for (final item in raw)
      if (item is String) item else '',
  ];
}

List<EffortSpan> _spans(Object? raw) {
  if (raw is! List) {
    return const <EffortSpan>[];
  }
  return <EffortSpan>[
    for (final item in raw)
      if (EffortSpan.tryParse(item) case final EffortSpan span) span,
  ];
}

List<int?> _reps(Object? raw) {
  if (raw is! List) {
    return const <int?>[];
  }
  return <int?>[
    for (final item in raw)
      if (item is int) item else null,
  ];
}
