import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no finished training leaves the board empty', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _session(id: 'light', kind: TrainingKind.lightCardio, minutes: 40),
      _session(
        id: 'gone',
        kind: TrainingKind.strength,
        minutes: 30,
      ).markDeleted(DateTime.utc(2026, 6, 2)),
    ]);

    expect(progress.isEmpty, isTrue);
  });

  test('a lift shows the maximum estimated from its sets', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _strength(
        id: 'later',
        day: 8,
        weights: const <String>['25 kg', '40 kg', '100 kg'],
        reps: const <List<int?>>[
          <int?>[5, 5, 5],
          <int?>[5, 5],
          <int?>[4, 4, 4],
        ],
      ),
      _strength(
        id: 'earlier',
        day: 1,
        weights: const <String>['20 kg', '40', '100 kg'],
        reps: const <List<int?>>[
          <int?>[5, 5, 2],
          <int?>[5, 5],
          <int?>[3, 3, 3],
        ],
      ),
    ], bodyWeightKg: 80);

    expect(_keys(progress), <String>[
      'strengthChin',
      'strengthDip',
      'strengthDeadlift',
    ]);
    final List<ProgressMetric> lifts = progress.sections.single.metrics;
    expect(lifts[0].topic, ProgressTopic.estimatedMax);
    expect(
      lifts[0].points.map((ProgressPoint point) => point.sessionId),
      <String>['earlier', 'later'],
    );
    // (100 / 0.87 + 100 / 0.87 + 100 / 0.95) / 3 - 80
    expect(lifts[0].points[0].value, closeTo(31.72, 0.01));
    expect(lifts[0].points[1].value, closeTo(40.69, 0.01));
    expect(lifts[2].points[0].value, closeTo(107.53, 0.01));
    expect(lifts[2].points[1].value, closeTo(111.11, 0.01));
    expect(lifts[2].points[1].sets, <int>[4, 4, 4]);
    expect(lifts[2].change, closeTo(3.58, 0.01));

    final ProgressMetric volume = lifts[0].more.single;
    expect(volume.topic, ProgressTopic.strengthVolume);
    expect(volume.points.map((ProgressPoint point) => point.value), <double>[
      240,
      375,
    ]);
  });

  test('without a body weight a pull-up only has its volume', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _strength(
        id: 'one',
        day: 1,
        weights: const <String>['20 kg', '', '100 kg'],
        reps: const <List<int?>>[
          <int?>[5],
          <int?>[5],
          <int?>[3],
        ],
      ),
    ]);

    expect(
      progress.sections.single.metrics.map((ProgressMetric line) => line.topic),
      <ProgressTopic>[ProgressTopic.strengthVolume, ProgressTopic.estimatedMax],
    );
  });

  test('pounds are converted before the volume is compared', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _strength(
        id: 'lb',
        day: 1,
        weights: const <String>['44 lb'],
        reps: const <List<int?>>[
          <int?>[10],
        ],
      ),
    ]);

    expect(
      progress.sections.single.metrics.single.last.value,
      closeTo(199.58, 0.05),
    );
  });

  test('a note instead of a weight shows nothing', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _strength(
        id: 'note',
        day: 1,
        weights: const <String>['BW+10'],
        reps: const <List<int?>>[
          <int?>[5],
        ],
      ),
    ], bodyWeightKg: 80);

    expect(progress.isEmpty, isTrue);
  });

  test('an EMOM adds the repetitions of each minute', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _session(
        id: 'emom-minutes',
        kind: TrainingKind.emom,
        minutes: 12,
        emomCounts: const <int>[4, 3],
        exerciseMoves: const <String>['goldChin', 'goldDips'],
        exerciseSetReps: const <List<int?>>[
          <int?>[10, 10, 10, 8],
          <int?>[6, 6, 5],
        ],
      ),
    ]);

    expect(_lastValues(progress), <double>[38, 17]);
  });

  test('an EMOM with one count multiplies it by its minutes', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _session(
        id: 'emom',
        kind: TrainingKind.emom,
        minutes: 30,
        exerciseReps: const <int?>[10, 8],
        emomCounts: const <int>[4, 6],
        exerciseMoves: const <String>['goldChin', 'goldDips'],
      ),
    ]);

    expect(_keys(progress), <String>['goldChin', 'goldDips']);
    expect(_lastValues(progress), <double>[40, 48]);
  });

  test('a simulation compares repetitions in a minute of work', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    SavedTraining gold(String id, int day, int minutes, int repetitions) {
      final DateTime at = start.add(Duration(days: day));
      return SavedTraining(
        id: id,
        startedAt: at,
        endedAt: at.add(Duration(minutes: minutes)),
        samples: const <HeartRateMeasurement>[],
        exerciseReps: <int?>[repetitions],
        effortSpans: <EffortSpan>[
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 0,
            round: 0,
            startedAt: at,
            endedAt: at.add(Duration(minutes: minutes)),
            prescribedSeconds: minutes * 60,
          ),
        ],
      );
    }

    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      gold('short', 0, 2, 20),
      gold('long', 7, 4, 36),
    ]);

    // More repetitions in all, but the pace fell from ten to nine.
    final ProgressMetric pace = progress.sections.single.metrics.single;
    expect(pace.topic, ProgressTopic.stationPace);
    expect(pace.change, -1);
    expect(pace.more.map((ProgressMetric line) => line.topic), <ProgressTopic>[
      ProgressTopic.stationTotal,
      ProgressTopic.sessionLength,
    ]);
    expect(pace.more.first.change, 16);
  });

  test('a simulation without repetitions shows its length', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _session(id: 'gold', kind: TrainingKind.gold, minutes: 12),
    ]);

    final ProgressMetric length = progress.sections.single.metrics.single;
    expect(length.topic, ProgressTopic.sessionLength);
    expect(length.last.value, 12 * 60);
  });

  test('Speed Fit compares only attempts with the same repetitions', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _sprint('ten', day: 1, seconds: 62, repetitions: 10),
      _sprint('ten-slower', day: 1, hour: 9, seconds: 70, repetitions: 10),
      _sprint('ten-later', day: 8, seconds: 58, repetitions: 10),
      _sprint('six', day: 9, seconds: 35, repetitions: 6),
      _sprint('unknown', day: 10, seconds: 48),
    ]);

    final List<ProgressMetric> lines = progress.sections.single.metrics;
    expect(lines.map((ProgressMetric line) => line.key), <String>[
      '',
      '6',
      '10',
    ]);
    // Ten was done on two days, so it is the one that can be compared.
    final ProgressMetric ten = lines.singleWhere(
      (ProgressMetric line) => line.isLead,
    );
    expect(ten.key, '10');
    expect(ten.points.map((ProgressPoint point) => point.sessionId), <String>[
      'ten',
      'ten-later',
    ]);
    expect(ten.change, -4);
  });

  test('a rest shorter than a minute gives no recovery', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    SavedTraining withRest(int seconds) {
      final DateTime next = start.add(Duration(seconds: 40 + seconds));
      return SavedTraining(
        id: 'gold',
        startedAt: start,
        endedAt: next.add(const Duration(seconds: 40)),
        samples: <HeartRateMeasurement>[
          for (var second = 0; second <= 80 + seconds; second += 5)
            HeartRateMeasurement(
              bpm: second < 40 ? 170 : 130,
              timestamp: start.add(Duration(seconds: second)),
            ),
        ],
        effortSpans: <EffortSpan>[
          for (final (int index, DateTime at) in <DateTime>[
            start,
            next,
          ].indexed)
            EffortSpan(
              phase: EffortPhase.work,
              exercise: index,
              round: 0,
              startedAt: at,
              endedAt: at.add(const Duration(seconds: 40)),
              prescribedSeconds: 40,
            ),
        ],
      );
    }

    expect(boutPulses(withRest(45)).first.drop, isNull);
    expect(boutPulses(withRest(60)).first.drop, 40);
    // The clock of the phone may cut a moment of the minute.
    expect(boutPulses(withRest(58)).first.drop, 40);
  });

  test(
    'a stored sprint stays a sprint when the easy stretch was saved as work',
    () {
      final DateTime start = DateTime.utc(2026, 12, 4, 13, 44);
      final CardioStyle? style = cardioStyleOf(
        SavedTraining(
          id: 'dec4',
          startedAt: start,
          endedAt: start.add(const Duration(minutes: 15)),
          kind: TrainingKind.cardio,
          cardioMode: 'sprint',
          samples: const <HeartRateMeasurement>[],
          effortSpans: <EffortSpan>[
            EffortSpan(
              phase: EffortPhase.work,
              exercise: 0,
              round: 0,
              startedAt: start,
              endedAt: start.add(const Duration(seconds: 165)),
              prescribedSeconds: 165,
            ),
            EffortSpan(
              phase: EffortPhase.rest,
              exercise: 0,
              round: 0,
              startedAt: start.add(const Duration(seconds: 165)),
              endedAt: start.add(const Duration(seconds: 180)),
              prescribedSeconds: 15,
            ),
          ],
        ),
      );

      expect(style, CardioStyle.sprint);
    },
  );

  test('a sprint charts the mean drop one minute after each peak', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      SavedTraining(
        id: 'sprint',
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 6)),
        kind: TrainingKind.cardio,
        cardioMode: 'sprint',
        samples: <HeartRateMeasurement>[
          HeartRateMeasurement(
            bpm: 180,
            timestamp: start.add(const Duration(seconds: 5)),
          ),
          HeartRateMeasurement(
            bpm: 150,
            timestamp: start.add(const Duration(seconds: 65)),
          ),
          HeartRateMeasurement(
            bpm: 130,
            timestamp: start.add(const Duration(seconds: 100)),
          ),
          HeartRateMeasurement(
            bpm: 170,
            timestamp: start.add(const Duration(minutes: 3, seconds: 5)),
          ),
          HeartRateMeasurement(
            bpm: 145,
            timestamp: start.add(const Duration(minutes: 4, seconds: 5)),
          ),
        ],
        effortSpans: <EffortSpan>[
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 0,
            round: 0,
            startedAt: start,
            endedAt: start.add(const Duration(seconds: 10)),
            prescribedSeconds: 10,
          ),
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 1,
            round: 0,
            startedAt: start.add(const Duration(minutes: 3)),
            endedAt: start.add(const Duration(minutes: 3, seconds: 10)),
            prescribedSeconds: 10,
          ),
        ],
      ),
    ]);

    final ProgressMetric recovery = progress.sections.single.recovery!;
    expect(recovery.topic, ProgressTopic.recovery);
    expect(recovery.last.value, 27.5);
    expect(recovery.more.map((ProgressMetric line) => line.last.value), <double>[
      175,
      147.5,
    ]);
  });

  test('sprints and longer intervals recover in lines of their own', () {
    SavedTraining cardio(String id, int day, String mode, int after) {
      final DateTime at = DateTime.utc(2026, 6, day, 8);
      final DateTime done = at.add(const Duration(seconds: 20));
      return SavedTraining(
        id: id,
        startedAt: at,
        endedAt: at.add(const Duration(minutes: 3)),
        kind: TrainingKind.cardio,
        cardioMode: mode,
        samples: <HeartRateMeasurement>[
          HeartRateMeasurement(bpm: 170, timestamp: done),
          HeartRateMeasurement(
            bpm: after,
            timestamp: done.add(const Duration(minutes: 1)),
          ),
        ],
        effortSpans: <EffortSpan>[
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 0,
            round: 0,
            startedAt: at,
            endedAt: done,
            prescribedSeconds: 20,
          ),
        ],
      );
    }

    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      cardio('steady', 2, 'steady', 150),
      cardio('sprint-later', 8, 'sprint', 130),
      cardio('sprint', 1, 'sprint', 140),
    ]);

    expect(
      progress.sections.map((ProgressSection section) => section.cardio),
      <CardioStyle>[CardioStyle.sprint, CardioStyle.steady],
    );
    final ProgressMetric sprint = progress.sections.first.recovery!;
    expect(sprint.points.map((ProgressPoint point) => point.value), <double>[
      30,
      40,
    ]);
    expect(progress.sections.last.recovery!.last.value, 20);
  });

  test('an unlabeled EMOM uses the saved plan names', () {
    final TrainingProgress progress = trainingProgress(
      <SavedTraining>[
        _session(
          id: 'emom',
          kind: TrainingKind.emom,
          minutes: 20,
          exerciseReps: const <int?>[12, 8],
          emomCounts: const <int>[4, 4],
        ),
      ],
      emomMoveNames: const <String>['goldChin', 'goldDips'],
    );

    expect(_keys(progress), <String>['goldChin', 'goldDips']);
  });

  test('EMOM reads the pulse right before the next minute', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      SavedTraining(
        id: 'emom',
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 3)),
        kind: TrainingKind.emom,
        exerciseReps: const <int?>[10],
        emomCounts: const <int>[2],
        exerciseMoves: const <String>['goldChin'],
        samples: <HeartRateMeasurement>[
          HeartRateMeasurement(
            bpm: 160,
            timestamp: start.add(const Duration(seconds: 20)),
          ),
          HeartRateMeasurement(
            bpm: 175,
            timestamp: start.add(const Duration(seconds: 45)),
          ),
          HeartRateMeasurement(
            bpm: 150,
            timestamp: start.add(const Duration(minutes: 1)),
          ),
          HeartRateMeasurement(
            bpm: 190,
            timestamp: start.add(const Duration(minutes: 1, seconds: 40)),
          ),
        ],
        effortSpans: <EffortSpan>[
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 0,
            round: 0,
            startedAt: start,
            endedAt: start.add(const Duration(minutes: 1)),
            prescribedSeconds: 60,
          ),
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 0,
            round: 1,
            startedAt: start.add(const Duration(minutes: 1)),
            endedAt: start.add(const Duration(minutes: 2)),
            prescribedSeconds: 60,
          ),
          EffortSpan(
            phase: EffortPhase.rest,
            exercise: 0,
            round: 1,
            startedAt: start.add(const Duration(minutes: 2)),
            endedAt: start.add(const Duration(minutes: 3)),
            prescribedSeconds: 60,
          ),
        ],
      ),
    ]);

    final ProgressMetric recovery = progress.sections.single.recovery!;
    expect(recovery.last.value, 25);
    // The last minute has no next one, so it is in none of the lines.
    expect(recovery.more.map((ProgressMetric line) => line.last.value), <double>[
      175,
      150,
    ]);
  });

  test('each minute keeps its peak and the drop to the next minute', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    final List<BoutPulse> pulses = boutPulses(
      SavedTraining(
        id: 'emom',
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 2)),
        kind: TrainingKind.emom,
        samples: <HeartRateMeasurement>[
          HeartRateMeasurement(
            bpm: 175,
            timestamp: start.add(const Duration(seconds: 45)),
          ),
          HeartRateMeasurement(
            bpm: 150,
            timestamp: start.add(const Duration(minutes: 1)),
          ),
          HeartRateMeasurement(
            bpm: 190,
            timestamp: start.add(const Duration(minutes: 1, seconds: 40)),
          ),
        ],
        effortSpans: <EffortSpan>[
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 0,
            round: 0,
            startedAt: start,
            endedAt: start.add(const Duration(minutes: 1)),
            prescribedSeconds: 60,
          ),
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 0,
            round: 1,
            startedAt: start.add(const Duration(minutes: 1)),
            endedAt: start.add(const Duration(minutes: 2)),
            prescribedSeconds: 60,
          ),
        ],
      ),
    );

    expect(pulses, hasLength(2));
    expect(pulses[0].peak, 175);
    expect(pulses[0].drop, 25);
    expect(pulses[1].peak, 190);
    expect(pulses[1].drop, isNull);
  });

  test('the last set drops across the cooldown minute', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    final DateTime done = start.add(const Duration(seconds: 40));
    final DateTime cooled = done.add(const Duration(minutes: 1));
    final List<BoutPulse> pulses = boutPulses(
      SavedTraining(
        id: 'strength',
        startedAt: start,
        endedAt: cooled,
        kind: TrainingKind.strength,
        samples: <HeartRateMeasurement>[
          HeartRateMeasurement(
            bpm: 150,
            timestamp: start.add(const Duration(seconds: 20)),
          ),
          HeartRateMeasurement(
            bpm: 168,
            timestamp: done.add(const Duration(seconds: 20)),
          ),
          HeartRateMeasurement(bpm: 132, timestamp: cooled),
        ],
        effortSpans: <EffortSpan>[
          EffortSpan(
            phase: EffortPhase.work,
            exercise: 2,
            round: 4,
            startedAt: start,
            endedAt: done,
            prescribedSeconds: 40,
          ),
          EffortSpan(
            phase: EffortPhase.rest,
            exercise: 2,
            round: 4,
            startedAt: done,
            endedAt: cooled,
            prescribedSeconds: 60,
          ),
        ],
      ),
    );

    expect(pulses, hasLength(1));
    expect(pulses.single.peak, 168);
    expect(pulses.single.drop, 36);
  });
}

List<String> _keys(TrainingProgress progress) => <String>[
  for (final ProgressMetric line in progress.sections.single.metrics) line.key,
];

List<double> _lastValues(TrainingProgress progress) => <double>[
  for (final ProgressMetric line in progress.sections.single.metrics)
    line.last.value,
];

SavedTraining _sprint(
  String id, {
  required int day,
  required int seconds,
  int hour = 8,
  int? repetitions,
}) {
  final DateTime start = DateTime(2026, 6, day, hour);
  return SavedTraining(
    id: id,
    startedAt: start,
    endedAt: start.add(Duration(seconds: seconds)),
    samples: const <HeartRateMeasurement>[],
    kind: TrainingKind.speedFit,
    exerciseReps: <int?>[?repetitions],
  );
}

SavedTraining _session({
  required String id,
  required TrainingKind kind,
  required int minutes,
  List<int?> exerciseReps = const <int?>[],
  List<List<int?>> exerciseSetReps = const <List<int?>>[],
  List<int> emomCounts = const <int>[],
  List<String> exerciseMoves = const <String>[],
}) {
  final DateTime started = DateTime.utc(2026, 6, 1, 8);
  return SavedTraining(
    id: id,
    startedAt: started,
    endedAt: started.add(Duration(minutes: minutes)),
    samples: const <HeartRateMeasurement>[],
    kind: kind,
    exerciseReps: exerciseReps,
    exerciseSetReps: exerciseSetReps,
    emomCounts: emomCounts,
    exerciseMoves: exerciseMoves,
  );
}

SavedTraining _strength({
  required String id,
  required int day,
  required List<String> weights,
  required List<List<int?>> reps,
}) {
  final DateTime started = DateTime.utc(2026, 6, day, 8);
  return SavedTraining(
    id: id,
    startedAt: started,
    endedAt: started.add(const Duration(minutes: 40)),
    samples: const <HeartRateMeasurement>[],
    kind: TrainingKind.strength,
    exerciseWeights: weights,
    exerciseSetReps: reps,
    exerciseMoves: const <String>[
      'strengthChin',
      'strengthDip',
      'strengthDeadlift',
    ],
  );
}
