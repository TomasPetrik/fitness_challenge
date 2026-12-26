import 'dart:math' as math;

import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/emom_reps.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/features/history/domain/station_reps.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/strength_work.dart';
part 'heart_progress.dart';

/// What one line on the Progress tab measures.
enum ProgressTopic {
  /// Maximum estimated from the sets of one lift, in kilograms.
  estimatedMax,

  /// Kilograms times the repetitions of one lift.
  strengthVolume,

  /// Repetitions of one EMOM exercise, added across its minutes.
  emomReps,

  /// Repetitions of a simulation in one minute of work.
  stationPace,

  /// Repetitions of all stations of a simulation.
  stationTotal,

  /// Length of the session, in seconds.
  sessionLength,

  /// Time of a Speed Fit attempt with one repetition count, in seconds.
  speedFitTime,

  /// How far the heart rate falls in the minute after an effort.
  recovery,

  /// Mean peak of the efforts.
  peakPulse,

  /// Mean heart rate when the recovery is read.
  recoveredPulse;

  bool get isLowerBetter => this == speedFitTime || this == recoveredPulse;

  bool get isKilograms => this == estimatedMax || this == strengthVolume;
}

/// Where the last result stands against the plan of its week.
enum ProgressVerdict { below, within, above }

/// One training on a line.
final class ProgressPoint {
  const ProgressPoint({
    required this.sessionId,
    required this.at,
    required this.value,
    this.week,
    this.target,
    this.loadKg,
    this.sets = const <int>[],
  });

  final String sessionId;
  final DateTime at;
  final double value;

  /// Week of the program. Null outside of it, and for a training that cannot
  /// be compared with the plan.
  final int? week;

  /// What the program expected that week.
  final ProgressTarget? target;

  /// Weight and repetitions of the sets behind a strength value.
  final double? loadKg;
  final List<int> sets;

  /// Room for a weight lifted exactly as planned.
  static const double _tolerance = 0.05;

  ProgressVerdict? get verdict {
    final ProgressTarget? target = this.target;
    if (target == null) {
      return null;
    }
    if (value < target.low - _tolerance) {
      return ProgressVerdict.below;
    }
    return value > target.high + _tolerance
        ? ProgressVerdict.above
        : ProgressVerdict.within;
  }
}

/// One line: a lift, an exercise, or a measure of the whole training.
final class ProgressMetric {
  const ProgressMetric({
    required this.topic,
    required this.kind,
    required this.points,
    this.key = '',
    this.cardio,
    this.band = const <ProgressBandPoint>[],
    this.testedMax,
    this.more = const <ProgressMetric>[],
    this.isLead = true,
  });

  final ProgressTopic topic;
  final TrainingKind kind;

  /// Set when [kind] is cardio.
  final CardioStyle? cardio;

  /// Move name such as `strengthChin`, or the repetitions of Speed Fit.
  /// Empty for a measure of the whole training.
  final String key;

  /// Oldest first, never empty.
  final List<ProgressPoint> points;

  /// The plan of every week, from the first one to the last.
  final List<ProgressBandPoint> band;

  /// Maximum from the test at the start of the program.
  final double? testedMax;

  /// Other measures of the same thing, shown under it.
  final List<ProgressMetric> more;

  /// False for the repetition counts of Speed Fit that wait on its page.
  final bool isLead;

  ProgressPoint get last => points.last;

  ProgressVerdict? get verdict => last.verdict;

  /// Null after a single training.
  double? get change =>
      points.length < 2 ? null : last.value - points.first.value;
}

/// The lines of one training type.
final class ProgressSection {
  const ProgressSection({
    required this.kind,
    this.cardio,
    this.metrics = const <ProgressMetric>[],
    this.recovery,
  });

  final TrainingKind kind;
  final CardioStyle? cardio;
  final List<ProgressMetric> metrics;
  final ProgressMetric? recovery;
}

/// Progression for the trainings that have some.
final class TrainingProgress {
  const TrainingProgress({
    required this.sections,
    this.week,
    this.weekCount,
  });

  final List<ProgressSection> sections;

  /// Week of the running program.
  final int? week;
  final int? weekCount;

  bool get isEmpty => sections.isEmpty;

  /// Lifts and exercises compared with the plan, and how many keep up.
  ({int keeping, int compared}) get plan {
    var keeping = 0;
    var compared = 0;
    for (final ProgressSection section in sections) {
      for (final ProgressMetric metric in section.metrics) {
        final ProgressVerdict? verdict = metric.verdict;
        if (verdict != null) {
          compared++;
          keeping += verdict == ProgressVerdict.below ? 0 : 1;
        }
      }
    }
    return (keeping: keeping, compared: compared);
  }
}

const List<TrainingKind> _kindOrder = <TrainingKind>[
  TrainingKind.strength,
  TrainingKind.emom,
  TrainingKind.gold,
  TrainingKind.silver,
  TrainingKind.bronze,
  TrainingKind.speedFit,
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

/// Builds one section per training type, oldest session first.
///
/// Light cardio is left out: it is recovery and has no progress target.
/// A deleted session is left out. [targets] come from the running program.
/// Without them the lines have no plan, and [bodyWeightKg] is the one of the
/// profile.
TrainingProgress trainingProgress(
  List<SavedTraining> trainings, {
  List<String> emomMoveNames = const <String>[],
  ProgramTargets? targets,
  double? bodyWeightKg,
  DateTime? now,
}) {
  final kept = <SavedTraining>[
    for (final training in trainings)
      if (!training.isDeleted && training.kind != TrainingKind.lightCardio)
        training,
  ];
  kept.sort((SavedTraining a, SavedTraining b) {
    final int byTime = a.startedAt.compareTo(b.startedAt);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  });
  List<SavedTraining> of(TrainingKind kind) => <SavedTraining>[
    for (final SavedTraining training in kept)
      if (training.kind == kind) training,
  ];
  final List<ProgressSection> sections = <ProgressSection>[
    for (final TrainingKind kind in _kindOrder)
      if (of(kind) case final List<SavedTraining> sessions
          when sessions.isNotEmpty)
        ProgressSection(
          kind: kind,
          metrics: switch (kind) {
            TrainingKind.strength => _strength(
              sessions,
              targets,
              targets?.bodyWeightKg ?? bodyWeightKg,
            ),
            TrainingKind.emom => _emom(sessions, emomMoveNames, targets),
            TrainingKind.speedFit => _speedFit(sessions),
            _ => _standard(kind, sessions),
          },
          recovery: _recovery(sessions, kind),
        ),
    for (final CardioStyle style in <CardioStyle>[
      CardioStyle.sprint,
      CardioStyle.steady,
    ])
      ProgressSection(
        kind: TrainingKind.cardio,
        cardio: style,
        recovery: _recovery(
          <SavedTraining>[
            for (final SavedTraining session in of(TrainingKind.cardio))
              if (cardioStyleOf(session) == style) session,
          ],
          TrainingKind.cardio,
          style: style,
        ),
      ),
  ];
  return TrainingProgress(
    sections: <ProgressSection>[
      for (final ProgressSection section in sections)
        if (section.metrics.isNotEmpty || section.recovery != null) section,
    ],
    week: now == null ? null : targets?.weekOf(now),
    weekCount: targets?.calendar.weekCount,
  );
}

List<ProgressMetric> _strength(
  List<SavedTraining> sessions,
  ProgramTargets? targets,
  double? bodyWeightKg,
) {
  final Map<String, List<ProgressPoint>> maxima =
      <String, List<ProgressPoint>>{};
  final Map<String, List<ProgressPoint>> volumes =
      <String, List<ProgressPoint>>{};
  for (final SavedTraining session in sessions) {
    final int? week = targets?.weekOf(session.startedAt);
    for (var index = 0; index < session.exerciseSetReps.length; index++) {
      final String key = _liftKey(session, index);
      final String raw = index < session.exerciseWeights.length
          ? session.exerciseWeights[index]
          : '';
      final List<int> sets = <int>[
        for (final int? repetitions in session.exerciseSetReps[index])
          if (repetitions != null && repetitions > 0) repetitions,
      ];
      final bool addsBody = liftAddsBodyWeight(key);
      final double? load = liftLoadKg(raw, addsBodyWeight: addsBody);
      ProgressPoint point(double value, [ProgressTarget? target]) {
        return ProgressPoint(
          sessionId: session.id,
          at: session.startedAt,
          value: value,
          week: week,
          target: target,
          loadKg: load,
          sets: sets,
        );
      }

      if (strengthLiftVolume(raw, sets) case final double volume) {
        (volumes[key] ??= <ProgressPoint>[]).add(point(volume));
      }
      // Without the body weight a pull-up has no comparable maximum.
      if (load == null || addsBody && bodyWeightKg == null) {
        continue;
      }
      final double? shown = shownStrength(
        load,
        sets,
        addedBodyWeightKg: addsBody ? bodyWeightKg! : 0,
      );
      if (shown != null) {
        (maxima[key] ??= <ProgressPoint>[]).add(
          point(shown, week == null ? null : targets!.strengthTarget(key, week)),
        );
      }
    }
  }
  ProgressMetric? volumeOf(String key) => volumes[key] == null
      ? null
      : ProgressMetric(
          topic: ProgressTopic.strengthVolume,
          kind: TrainingKind.strength,
          key: key,
          points: volumes[key]!,
        );
  return <ProgressMetric>[
    for (final String key in _orderedStrength(<String>{
      ...maxima.keys,
      ...volumes.keys,
    }))
      if (maxima[key] case final List<ProgressPoint> points)
        ProgressMetric(
          topic: ProgressTopic.estimatedMax,
          kind: TrainingKind.strength,
          key: key,
          points: points,
          band: targets?.strengthBand(key) ?? const <ProgressBandPoint>[],
          testedMax: targets?.testedMax(key),
          more: <ProgressMetric>[?volumeOf(key)],
        )
      else
        ?volumeOf(key),
  ];
}

List<ProgressMetric> _emom(
  List<SavedTraining> sessions,
  List<String> emomMoveNames,
  ProgramTargets? targets,
) {
  final Map<String, List<ProgressPoint>> whole =
      <String, List<ProgressPoint>>{};
  final Map<String, List<ProgressPoint>> short =
      <String, List<ProgressPoint>>{};
  for (final SavedTraining session in sessions) {
    final int? week = targets?.weekOf(session.startedAt);
    final int count = math.max(
      session.exerciseSetReps.length,
      session.exerciseReps.length,
    );
    for (var index = 0; index < count; index++) {
      final int? volume = emomExerciseVolume(session, index);
      if (volume == null) {
        continue;
      }
      final String key = _moveKey(session, index, emomMoveNames);
      final bool isShort =
          targets?.isShortEmom(session.startedAt, _minutes(session, index)) ??
          false;
      ((isShort ? short : whole)[key] ??= <ProgressPoint>[]).add(
        ProgressPoint(
          sessionId: session.id,
          at: session.startedAt,
          value: volume.toDouble(),
          week: isShort ? null : week,
          target: isShort || week == null
              ? null
              : targets!.emomTarget(key, week),
        ),
      );
    }
  }
  return <ProgressMetric>[
    for (final String key in <String>{...whole.keys, ...short.keys})
      ProgressMetric(
        topic: ProgressTopic.emomReps,
        kind: TrainingKind.emom,
        key: key,
        points: whole[key] ?? short[key]!,
        band: whole[key] == null
            ? const <ProgressBandPoint>[]
            : targets?.emomBand(key) ?? const <ProgressBandPoint>[],
      ),
  ];
}

int _minutes(SavedTraining session, int index) {
  if (index < session.emomCounts.length) {
    return session.emomCounts[index];
  }
  return index < session.exerciseSetReps.length
      ? session.exerciseSetReps[index].length
      : 0;
}

/// Repetitions per minute of work, because the plan makes the simulation
/// longer. Before any are written, only its length is known.
List<ProgressMetric> _standard(
  TrainingKind kind,
  List<SavedTraining> sessions,
) {
  final ProgressMetric? total = _session(
    ProgressTopic.stationTotal,
    kind,
    sessions,
    (SavedTraining session) => stationTotal(session)?.toDouble(),
  );
  final ProgressMetric? length = _session(
    ProgressTopic.sessionLength,
    kind,
    sessions,
    (SavedTraining session) => session.duration > Duration.zero
        ? session.duration.inSeconds.toDouble()
        : null,
  );
  final ProgressMetric? pace = _session(
    ProgressTopic.stationPace,
    kind,
    sessions,
    stationPace,
    more: <ProgressMetric>[?total, ?length],
  );
  return <ProgressMetric>[?pace ?? total ?? length];
}

/// One line per repetition count: an attempt with ten repetitions takes longer
/// than one with six, so only the same count is comparable. The best attempt
/// of a day stands for it.
List<ProgressMetric> _speedFit(List<SavedTraining> sessions) {
  final Map<int?, Map<DateTime, SavedTraining>> best =
      <int?, Map<DateTime, SavedTraining>>{};
  for (final SavedTraining session in sessions) {
    if (session.duration <= Duration.zero) {
      continue;
    }
    final int? written = session.exerciseReps.isEmpty
        ? null
        : session.exerciseReps.first;
    final int? repetitions = written == null || written <= 0 ? null : written;
    final Map<DateTime, SavedTraining> days = best[repetitions] ??=
        <DateTime, SavedTraining>{};
    final DateTime day = trainingDay(session.startedAt);
    final SavedTraining? other = days[day];
    if (other == null || session.duration < other.duration) {
      days[day] = session;
    }
  }
  final int? lead = _leadCount(best);
  final List<int?> counts = best.keys.toList()
    ..sort((int? a, int? b) => (a ?? 0).compareTo(b ?? 0));
  return <ProgressMetric>[
    for (final int? repetitions in counts)
      ProgressMetric(
        topic: ProgressTopic.speedFitTime,
        kind: TrainingKind.speedFit,
        key: repetitions == null ? '' : '$repetitions',
        isLead: repetitions == lead,
        points: <ProgressPoint>[
          for (final SavedTraining session in best[repetitions]!.values)
            ProgressPoint(
              sessionId: session.id,
              at: session.startedAt,
              value: session.duration.inMilliseconds / 1000,
            ),
        ],
      ),
  ];
}

/// The count that can be compared and was done last. Attempts without a count
/// come after all others.
int? _leadCount(Map<int?, Map<DateTime, SavedTraining>> best) {
  int rank(int? count) =>
      (count == null ? 0 : 2) + (best[count]!.length > 1 ? 1 : 0);
  int? lead = best.keys.firstOrNull;
  for (final int? count in best.keys) {
    final int byRank = rank(count).compareTo(rank(lead));
    final int byDay = best[count]!.keys.last.compareTo(best[lead]!.keys.last);
    if (byRank > 0 ||
        byRank == 0 && (byDay > 0 || byDay == 0 && (count ?? 0) > (lead ?? 0))) {
      lead = count;
    }
  }
  return lead;
}

ProgressMetric? _session(
  ProgressTopic topic,
  TrainingKind kind,
  List<SavedTraining> sessions,
  double? Function(SavedTraining training) read, {
  CardioStyle? cardio,
  List<ProgressMetric> more = const <ProgressMetric>[],
}) {
  final List<ProgressPoint> points = <ProgressPoint>[
    for (final SavedTraining session in sessions)
      if (read(session) case final double value)
        ProgressPoint(
          sessionId: session.id,
          at: session.startedAt,
          value: value,
        ),
  ];
  return points.isEmpty
      ? null
      : ProgressMetric(
          topic: topic,
          kind: kind,
          cardio: cardio,
          points: points,
          more: more,
        );
}

String _liftKey(SavedTraining training, int index) {
  return _storedMove(training, index) ??
      (index < _defaultLifts.length ? _defaultLifts[index] : 'lift$index');
}

String _moveKey(SavedTraining training, int index, List<String> fallback) {
  final String? stored = _storedMove(training, index);
  if (stored != null) {
    return stored;
  }
  return index < fallback.length && fallback[index].trim().isNotEmpty
      ? fallback[index].trim()
      : 'exercise$index';
}

String? _storedMove(SavedTraining training, int index) {
  if (index >= training.exerciseMoves.length) {
    return null;
  }
  final String name = training.exerciseMoves[index].trim();
  return name.isEmpty ? null : name;
}

List<String> _orderedStrength(Set<String> keys) {
  return <String>[
    for (final String key in _strengthOrder)
      if (keys.contains(key)) key,
    for (final String key in keys)
      if (!_strengthOrder.contains(key)) key,
  ];
}
