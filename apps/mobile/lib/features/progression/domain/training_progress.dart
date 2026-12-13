import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/emom_reps.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
part 'heart_progress.dart';

/// What one line on a progression chart measures.
enum ProgressMeasure {
  /// Kilograms times the repetitions of one strength lift.
  strengthVolume,

  /// Repetitions of one EMOM exercise, added across its minutes.
  emomVolume,

  /// Length of the finished session, in minutes.
  workMinutes,

  /// Exercises that have a logged result in one session.
  exerciseCount,

  /// Repetitions logged for one exercise.
  repetitions,

  /// Speed Fit finish time, in seconds.
  finishSeconds,

  /// Average heart rate of one session.
  averageHeart,

  /// Mean drop from the peak to the pulse at the next effort.
  pulseDrop,

  /// Prescribed work and rest, in seconds. Standards grow this each week.
  intervalLoad,

  /// Finished session length and prescribed work and rest, all in seconds.
  sessionTiming,

  /// Mean peak and mean drop of one cardio type, both in BPM.
  intervalHeart,

  /// Mean peak and the mean pulse after rest, both in BPM.
  sessionHeart,
}

/// One plotted session on a line.
final class ProgressPoint {
  const ProgressPoint({
    required this.sessionId,
    required this.at,
    required this.value,
  });

  final String sessionId;
  final DateTime at;
  final double value;
}

/// One exercise, or one whole-session measure, across repeated trainings.
final class ProgressSeries {
  const ProgressSeries({required this.key, required this.points});

  /// Move name such as `strengthChin`, or a measure id for a single line.
  final String key;
  final List<ProgressPoint> points;
}

/// Lines that share one vertical scale.
final class ProgressChart {
  const ProgressChart({required this.measure, required this.series});

  final ProgressMeasure measure;
  final List<ProgressSeries> series;
}

/// Every chart that belongs under one training name.
final class ProgressGroup {
  const ProgressGroup({required this.kind, required this.charts, this.cardio});

  final TrainingKind kind;
  final List<ProgressChart> charts;

  /// Set when [kind] is cardio and the lines belong to one type only.
  final CardioStyle? cardio;
}

/// Progression for the trainings that have some.
final class TrainingProgress {
  const TrainingProgress({required this.counted, required this.groups});

  /// Finished sessions that belong on this tab. Light cardio is not among them.
  final int counted;
  final List<ProgressGroup> groups;

  bool get isEmpty => counted == 0;
}

const List<TrainingKind> _kindOrder = <TrainingKind>[
  TrainingKind.strength,
  TrainingKind.emom,
  TrainingKind.gold,
  TrainingKind.silver,
  TrainingKind.bronze,
  TrainingKind.speedFit,
  TrainingKind.cardio,
];

const List<String> _strengthOrder = <String>[
  'strengthChin',
  'strengthDip',
  'strengthDeadlift',
  'strengthSquat',
];

const List<String> _defaultLifts = <String>[
  'strengthChin',
  'strengthDip',
  'strengthDeadlift',
];

/// Builds one group per repeated training kind, oldest session first.
///
/// Light cardio is left out: it is recovery and has no progress target.
/// A deleted session is left out. One finished session still produces a chart.
TrainingProgress trainingProgress(
  List<SavedTraining> trainings, {
  List<String> emomMoveNames = const <String>[],
}) {
  final kept = <SavedTraining>[
    for (final training in trainings)
      if (!training.isDeleted && training.kind != TrainingKind.lightCardio)
        training,
  ];
  kept.sort((SavedTraining a, SavedTraining b) {
    final int byTime = a.startedAt.compareTo(b.startedAt);
    if (byTime != 0) {
      return byTime;
    }
    return a.id.compareTo(b.id);
  });
  return TrainingProgress(
    counted: kept.length,
    groups: <ProgressGroup>[
      for (final TrainingKind kind in _kindOrder)
        if (kind == TrainingKind.cardio)
          ..._cardioGroups(_sessions(kept, kind))
        else if (_sessions(kept, kind) case final List<SavedTraining> sessions
            when sessions.isNotEmpty)
          if (_charts(kind, sessions, emomMoveNames)
              case final List<ProgressChart> charts when charts.isNotEmpty)
            ProgressGroup(kind: kind, charts: charts),
    ],
  );
}

List<SavedTraining> _sessions(
  List<SavedTraining> trainings,
  TrainingKind kind,
) {
  return <SavedTraining>[
    for (final training in trainings)
      if (training.kind == kind) training,
  ];
}

/// One card per cardio type. Sprint uses the mean floor instead of the drop.
List<ProgressGroup> _cardioGroups(List<SavedTraining> sessions) {
  return <ProgressGroup>[
    for (final CardioStyle style in <CardioStyle>[
      CardioStyle.sprint,
      CardioStyle.steady,
    ])
      if (_intervalHeart(<SavedTraining>[
            for (final SavedTraining session in sessions)
              if (cardioStyleOf(session) == style) session,
          ], floor: style == CardioStyle.sprint)
          case final ProgressChart chart)
        ProgressGroup(
          kind: TrainingKind.cardio,
          charts: <ProgressChart>[chart],
          cardio: style,
        ),
  ];
}

/// Average of each interval's peak, and either the pulse one minute later or the mean drop.
ProgressChart? _intervalHeart(
  List<SavedTraining> sessions, {
  required bool floor,
}) {
  final List<ProgressPoint> peaks = <ProgressPoint>[];
  final List<ProgressPoint> lows = <ProgressPoint>[];
  final List<ProgressPoint> troughs = <ProgressPoint>[];
  for (final SavedTraining session in sessions) {
    final List<BoutPulse> pulses = boutPulses(session);
    if (pulses.isEmpty) {
      continue;
    }
    var peakSum = 0;
    for (final BoutPulse pulse in pulses) {
      peakSum += pulse.peak;
    }
    peaks.add(
      ProgressPoint(
        sessionId: session.id,
        at: session.startedAt,
        value: peakSum / pulses.length,
      ),
    );
    if (floor) {
      final List<int> afterMinute = minuteFloors(session);
      if (afterMinute.isNotEmpty) {
        var sum = 0;
        for (final int bpm in afterMinute) {
          sum += bpm;
        }
        lows.add(
          ProgressPoint(
            sessionId: session.id,
            at: session.startedAt,
            value: sum / afterMinute.length,
          ),
        );
      }
      final List<int> bottoms = recoveryTroughs(session);
      if (bottoms.isNotEmpty) {
        var troughSum = 0;
        for (final int bpm in bottoms) {
          troughSum += bpm;
        }
        troughs.add(
          ProgressPoint(
            sessionId: session.id,
            at: session.startedAt,
            value: troughSum / bottoms.length,
          ),
        );
      }
      continue;
    }
    var dropSum = 0;
    var dropCount = 0;
    for (final BoutPulse pulse in pulses) {
      final int? drop = pulse.drop;
      if (drop == null) {
        continue;
      }
      dropSum += drop;
      dropCount += 1;
    }
    if (dropCount == 0) {
      continue;
    }
    lows.add(
      ProgressPoint(
        sessionId: session.id,
        at: session.startedAt,
        value: dropSum / dropCount,
      ),
    );
  }
  if (peaks.isEmpty && lows.isEmpty && troughs.isEmpty) {
    return null;
  }
  return ProgressChart(
    measure: ProgressMeasure.intervalHeart,
    series: <ProgressSeries>[
      if (peaks.isNotEmpty) ProgressSeries(key: 'meanPeak', points: peaks),
      if (lows.isNotEmpty)
        ProgressSeries(key: floor ? 'meanFloor' : 'meanDrop', points: lows),
      if (troughs.isNotEmpty)
        ProgressSeries(key: 'meanTrough', points: troughs),
    ],
  );
}

List<ProgressChart> _charts(
  TrainingKind kind,
  List<SavedTraining> sessions,
  List<String> emomMoveNames,
) {
  return switch (kind) {
    TrainingKind.strength => _strengthCharts(sessions),
    TrainingKind.emom => _emomCharts(sessions, emomMoveNames),
    TrainingKind.gold ||
    TrainingKind.silver ||
    TrainingKind.bronze => _standardCharts(kind, sessions),
    TrainingKind.speedFit => _present(<ProgressChart?>[
      _single(
        ProgressMeasure.finishSeconds,
        'finish',
        sessions,
        _finishSeconds,
      ),
    ]),
    TrainingKind.cardio => const <ProgressChart>[],
    TrainingKind.lightCardio => const <ProgressChart>[],
  };
}

List<ProgressChart> _strengthCharts(List<SavedTraining> sessions) {
  final Map<String, List<ProgressPoint>> buckets =
      <String, List<ProgressPoint>>{};
  for (final SavedTraining session in sessions) {
    final int count = _liftCount(session);
    for (var index = 0; index < count; index++) {
      final double? volume = strengthLiftVolume(
        index < session.exerciseWeights.length
            ? session.exerciseWeights[index]
            : '',
        index < session.exerciseSetReps.length
            ? session.exerciseSetReps[index]
            : const <int?>[],
      );
      if (volume == null) {
        continue;
      }
      _add(buckets, _liftKey(session, index), session, volume);
    }
  }
  final List<ProgressChart> volume = buckets.isEmpty
      ? _present(<ProgressChart?>[_duration(sessions)])
      : <ProgressChart>[
          ProgressChart(
            measure: ProgressMeasure.strengthVolume,
            series: <ProgressSeries>[
              for (final String key in _orderedStrength(buckets.keys))
                ProgressSeries(key: key, points: buckets[key]!),
            ],
          ),
        ];
  return <ProgressChart>[
    ...volume,
    ..._heartCharts(TrainingKind.strength, sessions),
  ];
}

List<ProgressChart> _emomCharts(
  List<SavedTraining> sessions,
  List<String> emomMoveNames,
) {
  final Map<String, List<ProgressPoint>> buckets =
      <String, List<ProgressPoint>>{};
  for (final SavedTraining session in sessions) {
    final int count =
        session.exerciseSetReps.length > session.exerciseReps.length
        ? session.exerciseSetReps.length
        : session.exerciseReps.length;
    for (var index = 0; index < count; index++) {
      final int? volume = _emomVolume(session, index);
      if (volume == null) {
        continue;
      }
      _add(
        buckets,
        _moveKey(session, index, emomMoveNames),
        session,
        volume.toDouble(),
      );
    }
  }
  final List<ProgressChart> volume = buckets.isEmpty
      ? _present(<ProgressChart?>[_duration(sessions)])
      : <ProgressChart>[
          ProgressChart(
            measure: ProgressMeasure.emomVolume,
            series: <ProgressSeries>[
              for (final MapEntry<String, List<ProgressPoint>> entry
                  in buckets.entries)
                ProgressSeries(key: entry.key, points: entry.value),
            ],
          ),
        ];
  return <ProgressChart>[
    ...volume,
    ..._heartCharts(TrainingKind.emom, sessions),
  ];
}

List<ProgressChart> _standardCharts(
  TrainingKind kind,
  List<SavedTraining> sessions,
) {
  return <ProgressChart>[
    ..._present(<ProgressChart?>[_standardTiming(sessions)]),
    ..._heartCharts(kind, sessions),
  ];
}

/// Session duration and the prescribed work and rest clock, all in seconds.
ProgressChart? _standardTiming(List<SavedTraining> sessions) {
  final List<ProgressPoint> duration = <ProgressPoint>[];
  final List<ProgressPoint> workClock = <ProgressPoint>[];
  final List<ProgressPoint> restClock = <ProgressPoint>[];
  for (final SavedTraining session in sessions) {
    final int seconds = session.duration.inSeconds;
    if (seconds > 0) {
      duration.add(
        ProgressPoint(
          sessionId: session.id,
          at: session.startedAt,
          value: seconds.toDouble(),
        ),
      );
    }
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
  if (duration.isEmpty && workClock.isEmpty && restClock.isEmpty) {
    return null;
  }
  return ProgressChart(
    measure: ProgressMeasure.sessionTiming,
    series: <ProgressSeries>[
      if (duration.isNotEmpty)
        ProgressSeries(key: 'duration', points: duration),
      if (workClock.isNotEmpty)
        ProgressSeries(key: 'workClock', points: workClock),
      if (restClock.isNotEmpty)
        ProgressSeries(key: 'restClock', points: restClock),
    ],
  );
}

ProgressChart? _duration(List<SavedTraining> sessions) {
  return _single(ProgressMeasure.workMinutes, 'duration', sessions, _minutes);
}

ProgressChart? _single(
  ProgressMeasure measure,
  String key,
  List<SavedTraining> sessions,
  double? Function(SavedTraining training) read,
) {
  final List<ProgressPoint> points = <ProgressPoint>[
    for (final SavedTraining session in sessions)
      if (read(session) case final double value)
        ProgressPoint(
          sessionId: session.id,
          at: session.startedAt,
          value: value,
        ),
  ];
  if (points.isEmpty) {
    return null;
  }
  return ProgressChart(
    measure: measure,
    series: <ProgressSeries>[ProgressSeries(key: key, points: points)],
  );
}

List<ProgressChart> _present(List<ProgressChart?> charts) {
  return <ProgressChart>[for (final ProgressChart? chart in charts) ?chart];
}

void _add(
  Map<String, List<ProgressPoint>> buckets,
  String key,
  SavedTraining session,
  double value,
) {
  (buckets[key] ??= <ProgressPoint>[]).add(
    ProgressPoint(sessionId: session.id, at: session.startedAt, value: value),
  );
}

int _liftCount(SavedTraining training) {
  var count = training.exerciseWeights.length;
  if (training.exerciseSetReps.length > count) {
    count = training.exerciseSetReps.length;
  }
  if (training.exerciseMoves.length > count) {
    count = training.exerciseMoves.length;
  }
  return count;
}

String _liftKey(SavedTraining training, int index) {
  if (index < training.exerciseMoves.length) {
    final String name = training.exerciseMoves[index].trim();
    if (name.isNotEmpty) {
      return name;
    }
  }
  if (index < _defaultLifts.length) {
    return _defaultLifts[index];
  }
  return 'lift$index';
}

List<String> _orderedStrength(Iterable<String> keys) {
  final List<String> seen = keys.toList();
  final Set<String> present = seen.toSet();
  return <String>[
    for (final String key in _strengthOrder)
      if (present.contains(key)) key,
    for (final String key in seen)
      if (!_strengthOrder.contains(key)) key,
  ];
}

int? _emomVolume(SavedTraining training, int index) {
  return emomExerciseVolume(training, index);
}

String _moveKey(
  SavedTraining training,
  int index, [
  List<String> fallback = const <String>[],
]) {
  if (index < training.exerciseMoves.length) {
    final String name = training.exerciseMoves[index].trim();
    if (name.isNotEmpty) {
      return name;
    }
  }
  if (index < fallback.length && fallback[index].trim().isNotEmpty) {
    return fallback[index].trim();
  }
  return 'exercise$index';
}

double _minutes(SavedTraining training) {
  final int seconds = training.duration.inSeconds;
  if (seconds <= 0) {
    return 0;
  }
  return seconds / 60;
}

double _finishSeconds(SavedTraining training) {
  final int milliseconds = training.duration.inMilliseconds;
  if (milliseconds <= 0) {
    return 0;
  }
  return milliseconds / 1000;
}

/// A plain number with an optional unit suffix, or null when it is a note.
double? _weightKilograms(String raw) {
  final RegExpMatch? match = RegExp(
    r'^(\d+(?:[.,]\d+)?)\s*(kg|lb)?$',
    caseSensitive: false,
  ).firstMatch(raw.trim());
  if (match == null) {
    return null;
  }
  final double? number = double.tryParse(match.group(1)!.replaceAll(',', '.'));
  if (number == null || number <= 0) {
    return null;
  }
  if ((match.group(2) ?? '').toLowerCase() == 'lb') {
    return number / 2.2046226218;
  }
  return number;
}

/// Kilograms times the repetitions logged across the sets of one lift.
double? strengthLiftVolume(String weight, List<int?> reps) {
  final double? kilograms = _weightKilograms(weight);
  if (kilograms == null) {
    return null;
  }
  var total = 0;
  for (final int? rep in reps) {
    if (rep != null && rep > 0) {
      total += rep;
    }
  }
  if (total <= 0) {
    return null;
  }
  return kilograms * total;
}
