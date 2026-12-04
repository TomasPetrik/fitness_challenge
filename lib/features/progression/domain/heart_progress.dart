part of 'training_progress.dart';

/// One line per exercise: the mean pulse drop across that session's efforts.
///
/// Older sessions have no stretches, so they add no point. Volume stays.
List<ProgressChart> _heartCharts(
  TrainingKind kind,
  List<SavedTraining> sessions, {
  List<String> emomMoveNames = const <String>[],
}) {
  final Map<String, List<ProgressPoint>> drops =
      <String, List<ProgressPoint>>{};
  final List<ProgressPoint> workClock = <ProgressPoint>[];
  final List<ProgressPoint> restClock = <ProgressPoint>[];
  for (final SavedTraining session in sessions) {
    final Map<int, List<int>> byExercise = <int, List<int>>{};
    for (final BoutPulse pulse in boutPulses(session)) {
      final int? drop = pulse.drop;
      if (drop == null) {
        continue;
      }
      (byExercise[pulse.exercise] ??= <int>[]).add(drop);
    }
    for (final MapEntry<int, List<int>> entry in byExercise.entries) {
      _add(
        drops,
        _heartKey(kind, session, entry.key, emomMoveNames),
        session,
        _meanDrop(entry.value),
      );
    }
    if (kind == TrainingKind.gold ||
        kind == TrainingKind.silver ||
        kind == TrainingKind.bronze) {
      final int? workSeconds = _prescribed(session, EffortPhase.work);
      final int? restSeconds = _prescribed(session, EffortPhase.rest);
      if (workSeconds != null) {
        workClock.add(
          ProgressPoint(
            sessionId: session.id,
            at: session.startedAt,
            value: workSeconds.toDouble(),
          ),
        );
      }
      if (restSeconds != null) {
        restClock.add(
          ProgressPoint(
            sessionId: session.id,
            at: session.startedAt,
            value: restSeconds.toDouble(),
          ),
        );
      }
    }
  }
  return _present(<ProgressChart?>[
    _multi(ProgressMeasure.pulseDrop, drops, kind),
    if (workClock.isNotEmpty || restClock.isNotEmpty)
      ProgressChart(
        measure: ProgressMeasure.intervalLoad,
        series: <ProgressSeries>[
          if (workClock.isNotEmpty)
            ProgressSeries(key: 'workClock', points: workClock),
          if (restClock.isNotEmpty)
            ProgressSeries(key: 'restClock', points: restClock),
        ],
      ),
  ]);
}

ProgressChart? _multi(
  ProgressMeasure measure,
  Map<String, List<ProgressPoint>> buckets,
  TrainingKind kind,
) {
  if (buckets.isEmpty) {
    return null;
  }
  final List<String> keys = kind == TrainingKind.strength
      ? _orderedStrength(buckets.keys)
      : buckets.keys.toList();
  return ProgressChart(
    measure: measure,
    series: <ProgressSeries>[
      for (final String key in keys)
        ProgressSeries(key: key, points: buckets[key]!),
    ],
  );
}

String _heartKey(
  TrainingKind kind,
  SavedTraining session,
  int exercise,
  List<String> emomMoveNames,
) {
  return switch (kind) {
    TrainingKind.strength => _liftKey(session, exercise),
    TrainingKind.emom => _moveKey(session, exercise, emomMoveNames),
    TrainingKind.gold ||
    TrainingKind.silver ||
    TrainingKind.bronze => _standardKey(kind, session, exercise),
    _ => 'exercise$exercise',
  };
}

int? _prescribed(SavedTraining session, EffortPhase phase) {
  for (final EffortSpan span in session.effortSpans) {
    if (span.phase == phase && span.prescribedSeconds > 0) {
      return span.prescribedSeconds;
    }
  }
  return null;
}

double _meanDrop(List<int> drops) {
  var sum = 0;
  for (final int drop in drops) {
    sum += drop;
  }
  return sum / drops.length;
}
