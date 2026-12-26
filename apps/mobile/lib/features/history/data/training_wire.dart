import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// JSON-safe training snapshot for isolate transfer ([compute]).
Map<String, Object?> trainingWireEncode(SavedTraining training) {
  return <String, Object?>{
    'id': training.id,
    'startedAt': training.startedAt.toUtc().toIso8601String(),
    'endedAt': training.endedAt.toUtc().toIso8601String(),
    'kind': training.kind.name,
    if (training.cardioMode != null) 'cardioMode': training.cardioMode!,
    if (training.deletedAt != null)
      'deletedAt': training.deletedAt!.toUtc().toIso8601String(),
    if (training.serverUpdatedAt != null)
      'serverUpdatedAt': training.serverUpdatedAt!.toUtc().toIso8601String(),
    if (training.hasExerciseReps)
      'exerciseReps': <Object?>[...training.exerciseReps],
    if (training.hasExerciseWeights)
      'exerciseWeights': <Object>[...training.exerciseWeights],
    if (training.exerciseSetReps.isNotEmpty)
      'exerciseSetReps': <Object>[
        for (final List<int?> sets in training.exerciseSetReps) <Object?>[...sets],
      ],
    if (training.hasEmomCounts) 'emomCounts': <int>[...training.emomCounts],
    if (training.hasExerciseMoves)
      'exerciseMoves': <String>[...training.exerciseMoves],
    if (training.effortSpans.isNotEmpty)
      'effortSpans': <Map<String, Object>>[
        for (final EffortSpan span in training.effortSpans) span.toJson(),
      ],
    'samples': <Map<String, Object>>[
      for (final HeartRateMeasurement sample in training.samples)
        <String, Object>{
          't': sample.timestamp.toUtc().toIso8601String(),
          'bpm': sample.bpm,
        },
    ],
  };
}

SavedTraining trainingWireDecode(Map<String, Object?> json) {
  final Map<String, dynamic> row = Map<String, dynamic>.from(json);
  final Object? samplesJson = row['samples'];
  final List<HeartRateMeasurement> samples = <HeartRateMeasurement>[];
  if (samplesJson is List<dynamic>) {
    for (final Object? item in samplesJson) {
      if (item is! Map) {
        continue;
      }
      final Map<String, dynamic> sample = Map<String, dynamic>.from(item);
      samples.add(
        HeartRateMeasurement(
          bpm: sample['bpm'] as int,
          timestamp: DateTime.parse(sample['t'] as String),
        ),
      );
    }
  }
  final List<String> weights = _weights(row['exerciseWeights']);
  final List<List<int?>> setReps = _setReps(row['exerciseSetReps']);
  final List<String> moves = _moves(row['exerciseMoves']);
  return SavedTraining(
    id: row['id'] as String,
    startedAt: DateTime.parse(row['startedAt'] as String),
    endedAt: DateTime.parse(row['endedAt'] as String),
    deletedAt: row['deletedAt'] is String
        ? DateTime.parse(row['deletedAt'] as String)
        : null,
    serverUpdatedAt: row['serverUpdatedAt'] is String
        ? DateTime.parse(row['serverUpdatedAt'] as String)
        : null,
    exerciseReps: _reps(row['exerciseReps']),
    exerciseWeights: weights,
    exerciseSetReps: setReps,
    emomCounts: _counts(row['emomCounts']),
    exerciseMoves: moves,
    effortSpans: _spans(row['effortSpans']),
    kind: TrainingKindLabel.parseStored(
      row['kind'],
      weights: weights,
      setReps: setReps,
      moves: moves,
    ),
    cardioMode: row['cardioMode'] is String ? row['cardioMode'] as String : null,
    samples: List<HeartRateMeasurement>.unmodifiable(samples),
  );
}

List<SavedTraining> trainingsFromWireMaps(List<Map<String, Object?>> rows) {
  return <SavedTraining>[
    for (final Map<String, Object?> row in rows) trainingWireDecode(row),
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

List<EffortSpan> _spans(Object? raw) {
  if (raw is! List) {
    return const <EffortSpan>[];
  }
  return <EffortSpan>[
    for (final Object? item in raw)
      if (EffortSpan.tryParse(item) case final EffortSpan span) span,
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