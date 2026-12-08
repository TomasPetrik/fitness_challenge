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
    expect(progress.groups, isEmpty);
  });

  test('one strength session still charts the volume of each lift', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _strength(
        id: 'one',
        day: 1,
        weights: const <String>['20 kg', '40', '100 kg'],
        reps: const <List<int?>>[
          <int?>[5, 5, 2],
          <int?>[5, 5],
          <int?>[3, 3, 3],
        ],
      ),
    ]);

    expect(progress.counted, 1);
    final ProgressChart chart = progress.groups.single.charts.single;
    expect(chart.measure, ProgressMeasure.strengthVolume);
    expect(chart.series.map((ProgressSeries series) => series.key), <String>[
      'strengthChin',
      'strengthDip',
      'strengthDeadlift',
    ]);
    expect(chart.series[0].points.single.value, 240);
    expect(chart.series[1].points.single.value, 400);
    expect(chart.series[2].points.single.value, 900);
  });

  test('a repeated strength session extends the same lines', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _strength(
        id: 'later',
        day: 8,
        weights: const <String>['25 kg', '40 kg', '100 kg'],
        reps: const <List<int?>>[
          <int?>[5, 5, 5],
          <int?>[5, 5],
          <int?>[3, 3, 3],
        ],
      ),
      _strength(
        id: 'earlier',
        day: 1,
        weights: const <String>['20 kg', '40 kg', '100 kg'],
        reps: const <List<int?>>[
          <int?>[5, 5, 2],
          <int?>[5, 5],
          <int?>[3, 3, 3],
        ],
      ),
    ]);

    final ProgressSeries chin = progress.groups.single.charts.single.series[0];
    expect(chin.points.map((ProgressPoint point) => point.value), <double>[
      240,
      375,
    ]);
    expect(chin.points.map((ProgressPoint point) => point.sessionId), <String>[
      'earlier',
      'later',
    ]);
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
      progress.groups.single.charts.single.series.single.points.single.value,
      closeTo(199.58, 0.05),
    );
  });

  test('a note instead of a weight falls back to the session length', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _strength(
        id: 'note',
        day: 1,
        weights: const <String>['BW+10'],
        reps: const <List<int?>>[
          <int?>[5],
        ],
        minutes: 45,
      ),
    ]);

    final ProgressChart chart = progress.groups.single.charts.single;
    expect(chart.measure, ProgressMeasure.workMinutes);
    expect(chart.series.single.points.single.value, 45);
  });

  test('emom volume adds the repetitions of each minute', () {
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

    final ProgressChart chart = progress.groups.single.charts.single;
    expect(chart.measure, ProgressMeasure.emomVolume);
    expect(chart.series[0].points.single.value, 38);
    expect(chart.series[1].points.single.value, 17);
  });

  test('emom volume is repetitions times the minutes of that exercise', () {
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

    final ProgressChart chart = progress.groups.single.charts.single;
    expect(chart.measure, ProgressMeasure.emomVolume);
    expect(chart.series[0].key, 'goldChin');
    expect(chart.series[0].points.single.value, 40);
    expect(chart.series[1].points.single.value, 48);
  });

  test('a standard charts work, then exercise count and repetitions', () {
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _session(
        id: 'gold',
        kind: TrainingKind.gold,
        minutes: 12,
        exerciseReps: const <int?>[20, null, 15],
      ),
    ]);

    final List<ProgressChart> charts = progress.groups.single.charts;
    expect(
      charts.map((ProgressChart chart) => chart.measure),
      <ProgressMeasure>[
        ProgressMeasure.workMinutes,
        ProgressMeasure.exerciseCount,
        ProgressMeasure.repetitions,
      ],
    );
    expect(charts[0].series.single.points.single.value, 12);
    expect(charts[1].series.single.points.single.value, 2);
    expect(
      charts[2].series.map((ProgressSeries series) => series.key),
      <String>['goldChin', 'goldDips'],
    );
    expect(charts[2].series[1].points.single.value, 15);
  });

  test('speed fit charts the finish time', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      SavedTraining(
        id: 'sprint',
        startedAt: start,
        endedAt: start.add(const Duration(seconds: 48, milliseconds: 300)),
        samples: const <HeartRateMeasurement>[],
        kind: TrainingKind.speedFit,
      ),
    ]);

    expect(
      progress.groups.map((ProgressGroup group) => group.kind),
      <TrainingKind>[TrainingKind.speedFit],
    );
    expect(
      progress.groups.single.charts.single.series.single.points.single.value,
      closeTo(48.3, 0.001),
    );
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

    final List<ProgressSeries> series =
        progress.groups.single.charts.single.series;
    expect(series.map((ProgressSeries line) => line.key), <String>[
      'meanPeak',
      'meanFloor',
      'meanTrough',
    ]);
    expect(series[1].points.single.value, 147.5);
    expect(series[2].points.single.value, 137.5);
  });

  test('cardio progress is the mean peak and the mean drop of one type', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    final DateTime later = start.add(const Duration(days: 7));
    final TrainingProgress progress = trainingProgress(<SavedTraining>[
      _cardio(
        id: 'steady',
        at: start.add(const Duration(days: 1)),
        workSeconds: 20,
        peaks: const <int>[150, 160],
        floors: const <int>[120, 130],
      ),
      _cardio(
        id: 'sprint-later',
        at: later,
        workSeconds: 10,
        peaks: const <int>[170],
        floors: const <int>[140],
      ),
      _cardio(
        id: 'sprint-earlier',
        at: start,
        workSeconds: 10,
        peaks: const <int>[160, 180],
        floors: const <int>[140],
      ),
    ]);

    expect(progress.groups, hasLength(2));
    expect(progress.groups[0].cardio, CardioStyle.sprint);
    expect(progress.groups[1].cardio, CardioStyle.steady);
    final ProgressChart sprint = progress.groups[0].charts.single;
    expect(sprint.measure, ProgressMeasure.intervalHeart);
    expect(sprint.series.map((ProgressSeries series) => series.key), <String>[
      'meanPeak',
      'meanTrough',
    ]);
    expect(
      sprint.series[0].points.map((ProgressPoint point) => point.value),
      <double>[170, 170],
    );
    expect(
      sprint.series[0].points.map((ProgressPoint point) => point.sessionId),
      <String>['sprint-earlier', 'sprint-later'],
    );
    expect(progress.groups[1].charts.single.series[0].points.single.value, 155);
    expect(progress.groups[1].charts.single.series[1].points.single.value, 30);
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

    expect(
      progress.groups.single.charts.single.series.map(
        (ProgressSeries series) => series.key,
      ),
      <String>['goldChin', 'goldDips'],
    );
  });

  test('work heart rate and recovery use the recorded stretches', () {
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

    final ProgressChart heart = progress.groups.single.charts.firstWhere(
      (ProgressChart chart) => chart.measure == ProgressMeasure.sessionHeart,
    );
    expect(heart.series.map((ProgressSeries series) => series.key), <String>[
      'meanPeak',
      'meanBeforeMinute',
    ]);
    expect(heart.series[0].points.single.value, 182.5);
    expect(heart.series[1].points.single.value, 150);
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

SavedTraining _cardio({
  required String id,
  required DateTime at,
  required int workSeconds,
  required List<int> peaks,
  required List<int> floors,
}) {
  const Duration window = Duration(minutes: 3);
  final List<HeartRateMeasurement> samples = <HeartRateMeasurement>[];
  final List<EffortSpan> spans = <EffortSpan>[];
  for (var index = 0; index < peaks.length; index++) {
    final DateTime start = at.add(window * index);
    final DateTime workEnd = start.add(Duration(seconds: workSeconds));
    final bool last = index == peaks.length - 1;
    spans.add(
      EffortSpan(
        phase: EffortPhase.work,
        exercise: index,
        round: 0,
        startedAt: start,
        endedAt: workEnd,
        prescribedSeconds: workSeconds,
      ),
    );
    samples.add(
      HeartRateMeasurement(
        bpm: peaks[index],
        timestamp: start.add(const Duration(seconds: 1)),
      ),
    );
    if (index >= floors.length) {
      continue;
    }
    if (!last) {
      samples.add(
        HeartRateMeasurement(
          bpm: floors[index],
          timestamp: at.add(window * (index + 1)),
        ),
      );
      continue;
    }
    final DateTime cooled = workEnd.add(const Duration(seconds: 30));
    spans.add(
      EffortSpan(
        phase: EffortPhase.rest,
        exercise: index,
        round: 0,
        startedAt: workEnd,
        endedAt: cooled,
        prescribedSeconds: 30,
      ),
    );
    samples.add(HeartRateMeasurement(bpm: floors[index], timestamp: cooled));
  }
  return SavedTraining(
    id: id,
    startedAt: at,
    endedAt: at.add(window * peaks.length),
    samples: samples,
    kind: TrainingKind.cardio,
    effortSpans: spans,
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
  int minutes = 40,
}) {
  final DateTime started = DateTime.utc(2026, 6, day, 8);
  return SavedTraining(
    id: id,
    startedAt: started,
    endedAt: started.add(Duration(minutes: minutes)),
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
