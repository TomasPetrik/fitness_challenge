import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/entry/data/entry_history_compute.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

final class FileTrainingHistoryRepository implements TrainingHistoryRepository {
  FileTrainingHistoryRepository(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'training_history.json';

  @override
  Future<List<SavedTraining>> loadAll() async {
    final file = await _file();
    if (!file.existsSync()) {
      return const <SavedTraining>[];
    }
    final List<SavedTraining> trainings = await parseLocalHistoryFileInBackground(
      await file.readAsString(),
    );
    trainings.sort(
      (SavedTraining a, SavedTraining b) => b.startedAt.compareTo(a.startedAt),
    );
    return <SavedTraining>[
      for (final SavedTraining training in trainings)
        if (!training.isDeleted) training,
    ];
  }

  @override
  Future<List<SavedTraining>> loadDeleted() async {
    final trainings = await _readAll();
    return <SavedTraining>[
      for (final training in trainings)
        if (training.isDeleted) training,
    ];
  }

  @override
  Future<SavedTraining?> load(String id) async {
    final trainings = await _readAll();
    for (final training in trainings) {
      if (training.id == id && !training.isDeleted) {
        return training;
      }
    }
    return null;
  }

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    final current = await _readAll();
    var stored = training;
    for (final existing in current) {
      if (existing.id != training.id) {
        continue;
      }
      if (existing.isDeleted && !training.isDeleted) {
        stored = existing;
        break;
      }
      final keepReps =
          !replaceLoggedWork &&
          !training.hasExerciseReps &&
          existing.hasExerciseReps;
      final keepWeights =
          !replaceLoggedWork &&
          !training.hasExerciseWeights &&
          existing.hasExerciseWeights;
      final keepSets =
          !replaceLoggedWork &&
          training.exerciseSetReps.isEmpty &&
          existing.exerciseSetReps.isNotEmpty;
      final keepCounts = !training.hasEmomCounts && existing.hasEmomCounts;
      final keepMoves = !training.hasExerciseMoves && existing.hasExerciseMoves;
      final keepSpans =
          training.effortSpans.isEmpty && existing.effortSpans.isNotEmpty;
      if (keepReps ||
          keepWeights ||
          keepSets ||
          keepCounts ||
          keepMoves ||
          keepSpans) {
        stored = SavedTraining(
          id: training.id,
          startedAt: training.startedAt,
          endedAt: training.endedAt,
          samples: training.samples,
          deletedAt: training.deletedAt ?? existing.deletedAt,
          exerciseReps: keepReps
              ? existing.exerciseReps
              : training.exerciseReps,
          exerciseWeights: keepWeights
              ? existing.exerciseWeights
              : training.exerciseWeights,
          exerciseSetReps: keepSets
              ? existing.exerciseSetReps
              : training.exerciseSetReps,
          emomCounts: keepCounts ? existing.emomCounts : training.emomCounts,
          exerciseMoves: keepMoves
              ? existing.exerciseMoves
              : training.exerciseMoves,
          effortSpans: keepSpans ? existing.effortSpans : training.effortSpans,
          kind: training.kind,
          cardioMode: training.cardioMode,
        );
      }
      stored = _keepingKind(stored, existing.kind);
      stored = _keepingCardio(stored, existing.cardioMode);
      break;
    }
    final next = <SavedTraining>[
      stored,
      for (final existing in current)
        if (existing.id != stored.id) existing,
    ];
    await _write(next);
  }

  @override
  Future<void> delete(String id) async {
    final current = await _readAll();
    final deletedAt = DateTime.now().toUtc();
    final next = <SavedTraining>[
      for (final training in current)
        if (training.id == id) training.markDeleted(deletedAt) else training,
    ];
    await _write(next);
  }

  /// Removes these rows from the phone without marking them deleted.
  Future<void> drop(Set<String> ids) async {
    if (ids.isEmpty) {
      return;
    }
    final List<SavedTraining> current = await _readAll();
    await _write(<SavedTraining>[
      for (final SavedTraining training in current)
        if (!ids.contains(training.id)) training,
    ]);
  }

  /// Stores a copy that the active history will no longer show.
  Future<void> archive(List<SavedTraining> trainings) async {
    if (trainings.isEmpty) {
      return;
    }
    final Directory directory = await _directory();
    final File file = File('${directory.path}/training_history_archive.json');
    final List<SavedTraining> existing = file.existsSync()
        ? _decodeList(jsonDecode(await file.readAsString()))
        : const <SavedTraining>[];
    final Set<String> known = <String>{
      for (final SavedTraining training in existing) training.id,
    };
    final String payload = jsonEncode(<Map<String, Object>>[
      for (final SavedTraining training in <SavedTraining>[
        ...existing,
        for (final SavedTraining training in trainings)
          if (!known.contains(training.id)) training,
      ])
        _encode(training),
    ]);
    final File temporary = File('${file.path}.tmp');
    await temporary.writeAsString(payload, flush: true);
    await temporary.rename(file.path);
  }

  /// Clears the phone's history without telling the server.
  Future<void> erase() async {
    await _write(const <SavedTraining>[]);
  }

  Future<List<SavedTraining>> _readAll() async {
    final file = await _file();
    if (!file.existsSync()) {
      return const <SavedTraining>[];
    }
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List<dynamic>) {
      return const <SavedTraining>[];
    }
    final trainings = <SavedTraining>[
      for (final item in decoded)
        if (item is Map) _decode(Map<String, dynamic>.from(item)),
    ];
    trainings.sort(
      (SavedTraining a, SavedTraining b) => b.startedAt.compareTo(a.startedAt),
    );
    return trainings;
  }

  List<SavedTraining> _decodeList(Object? decoded) {
    if (decoded is! List<dynamic>) {
      return const <SavedTraining>[];
    }
    return <SavedTraining>[
      for (final Object? item in decoded)
        if (item is Map) _decode(Map<String, dynamic>.from(item)),
    ];
  }

  Future<void> _write(List<SavedTraining> trainings) async {
    final file = await _file();
    final payload = jsonEncode(<Map<String, Object>>[
      for (final item in trainings) _encode(item),
    ]);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(payload, flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}

SavedTraining _keepingKind(SavedTraining incoming, TrainingKind stored) {
  final kind = TrainingKindLabel.keepSpecific(stored, incoming.kind);
  if (kind == incoming.kind) {
    return incoming;
  }
  return SavedTraining(
    id: incoming.id,
    startedAt: incoming.startedAt,
    endedAt: incoming.endedAt,
    samples: incoming.samples,
    deletedAt: incoming.deletedAt,
    exerciseReps: incoming.exerciseReps,
    exerciseWeights: incoming.exerciseWeights,
    exerciseSetReps: incoming.exerciseSetReps,
    emomCounts: incoming.emomCounts,
    exerciseMoves: incoming.exerciseMoves,
    effortSpans: incoming.effortSpans,
    kind: kind,
    cardioMode: incoming.cardioMode,
  );
}

SavedTraining _keepingCardio(SavedTraining incoming, String? stored) {
  final String? mode = incoming.cardioMode;
  if ((mode != null && mode.isNotEmpty) || stored == null || stored.isEmpty) {
    return incoming;
  }
  return SavedTraining(
    id: incoming.id,
    startedAt: incoming.startedAt,
    endedAt: incoming.endedAt,
    samples: incoming.samples,
    deletedAt: incoming.deletedAt,
    exerciseReps: incoming.exerciseReps,
    exerciseWeights: incoming.exerciseWeights,
    exerciseSetReps: incoming.exerciseSetReps,
    emomCounts: incoming.emomCounts,
    exerciseMoves: incoming.exerciseMoves,
    effortSpans: incoming.effortSpans,
    kind: incoming.kind,
    cardioMode: stored,
  );
}

Map<String, Object> _encode(SavedTraining training) {
  return <String, Object>{
    'id': training.id,
    'startedAt': training.startedAt.toUtc().toIso8601String(),
    'endedAt': training.endedAt.toUtc().toIso8601String(),
    'kind': training.kind.name,
    if (training.cardioMode != null) 'cardioMode': training.cardioMode!,
    if (training.deletedAt != null)
      'deletedAt': training.deletedAt!.toUtc().toIso8601String(),
    if (training.hasExerciseReps)
      'exerciseReps': <Object?>[...training.exerciseReps],
    if (training.hasExerciseWeights)
      'exerciseWeights': <Object>[...training.exerciseWeights],
    if (training.exerciseSetReps.isNotEmpty)
      'exerciseSetReps': <Object>[
        for (final sets in training.exerciseSetReps) <Object?>[...sets],
      ],
    if (training.hasEmomCounts) 'emomCounts': <int>[...training.emomCounts],
    if (training.hasExerciseMoves)
      'exerciseMoves': <String>[...training.exerciseMoves],
    if (training.effortSpans.isNotEmpty)
      'effortSpans': <Map<String, Object>>[
        for (final EffortSpan span in training.effortSpans) span.toJson(),
      ],
    'samples': <Map<String, Object>>[
      for (final sample in training.samples)
        <String, Object>{
          't': sample.timestamp.toUtc().toIso8601String(),
          'bpm': sample.bpm,
        },
    ],
  };
}

SavedTraining _decode(Map<String, dynamic> json) {
  final samplesJson = json['samples'];
  final samples = <HeartRateMeasurement>[];
  if (samplesJson is List<dynamic>) {
    for (final item in samplesJson) {
      if (item is! Map) {
        continue;
      }
      final sample = Map<String, dynamic>.from(item);
      samples.add(
        HeartRateMeasurement(
          bpm: sample['bpm'] as int,
          timestamp: DateTime.parse(sample['t'] as String),
        ),
      );
    }
  }
  final weights = _weights(json['exerciseWeights']);
  final setReps = _setReps(json['exerciseSetReps']);
  final moves = _moves(json['exerciseMoves']);
  return SavedTraining(
    id: json['id'] as String,
    startedAt: DateTime.parse(json['startedAt'] as String),
    endedAt: DateTime.parse(json['endedAt'] as String),
    deletedAt: json['deletedAt'] is String
        ? DateTime.parse(json['deletedAt'] as String)
        : null,
    exerciseReps: _reps(json['exerciseReps']),
    exerciseWeights: weights,
    exerciseSetReps: setReps,
    emomCounts: _counts(json['emomCounts']),
    exerciseMoves: moves,
    effortSpans: _spans(json['effortSpans']),
    kind: TrainingKindLabel.parseStored(
      json['kind'],
      weights: weights,
      setReps: setReps,
      moves: moves,
    ),
    cardioMode: json['cardioMode'] is String
        ? json['cardioMode'] as String
        : null,
    samples: List<HeartRateMeasurement>.unmodifiable(samples),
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

List<String> _weights(Object? raw) {
  if (raw is! List) {
    return const <String>[];
  }
  return <String>[
    for (final item in raw)
      if (item is String) item else '',
  ];
}

List<int> _counts(Object? raw) {
  if (raw is! List) {
    return const <int>[];
  }
  return <int>[
    for (final item in raw)
      if (item is int && item > 0) item,
  ];
}

List<String> _moves(Object? raw) {
  if (raw is! List) {
    return const <String>[];
  }
  return <String>[
    for (final item in raw)
      if (item is String && item.isNotEmpty) item,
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
