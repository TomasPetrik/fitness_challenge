import 'dart:math' as math;

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';

/// Same formulas as the script in `apps/marketing/plan-profesional-2.html`.
///
/// `tools/program-calculator/gen-fixture.mjs` runs that script and the tests
/// compare the numbers, so a change here needs the same change there.
///
/// The preparation begins on [start], which matters only with an end date.
ProgramSchedule calculateProgram(ProgramInputs rawInputs, {DateTime? start}) {
  final ProgramInputs inputs = rawInputs.normalized();
  final ProgramPeriod period = start == null
      ? ProgramPeriod.weeks(
          DateTime(0),
          inputs.totalMonths * ProgramSchedule.weeksPerMonth,
        )
      : inputs.periodFrom(start);
  final int complexWeekCount = period.complexWeekCount;
  final int strengthPhaseWeeks = period.strengthWeekCount;
  final bool fromTest = inputs.maxEntryMode == MaxEntryMode.repetitionTest;
  final List<StrengthLift> lifts = <StrengthLift>[
    StrengthLift.pullUp,
    StrengthLift.dip,
    StrengthLift.deadlift,
    if (strengthPhaseWeeks > 0) StrengthLift.squat,
  ];
  final Map<StrengthLift, double> estimated = <StrengthLift, double>{
    if (fromTest)
      for (final StrengthLift lift in lifts)
        lift: _estimatedOneRepMax(lift, inputs),
  };
  return ProgramSchedule(
    estimatedOneRepMaxKg: estimated,
    strengthPhaseWeeks: strengthPhaseWeeks,
    strengthWeeks: _strengthWeeks(
      progressions: <StrengthLift, _LoadProgression>{
        for (final StrengthLift lift in lifts)
          lift: _LoadProgression(
            lift: lift,
            oneRepMaxKg: estimated[lift] ?? inputs.lift(lift).loadKg,
            bodyWeightKg: inputs.bodyWeightKg,
          ),
      },
      weekCount: strengthPhaseWeeks + complexWeekCount,
      strengthPhaseWeeks: strengthPhaseWeeks,
    ),
    complexWeeks: _complexWeeks(inputs, complexWeekCount),
    goldLoads: inputs.level == StandardLevel.gold
        ? _goldLoads(inputs.sex)
        : null,
  );
}

const int _deloadEveryWeeks = 4;

/// The last two weeks use all six exercises.
const int _fullSimulationWeeks = 2;

const List<ProgramExercise> _emomOrder = <ProgramExercise>[
  ProgramExercise.pullUp,
  ProgramExercise.burpee,
  ProgramExercise.dip,
  ProgramExercise.legRaise,
  ProgramExercise.squat,
  ProgramExercise.lunge,
];

const int _sprintBlockSeconds = 15 * 60;
const int _sprintWorkSeconds = 10;
const List<int> _sprintWindows = <int>[180, 165, 150, 135, 120];

const int _tempoBlockSeconds = 30 * 60;
const List<int> _tempoWork = <int>[15, 20, 20, 25, 25, 30, 30, 30];
const List<int> _tempoWindows = <int>[180, 180, 165, 165, 150, 150, 135, 120];

/// `Math.round` in JavaScript: an exact half goes up, also below zero.
double _roundHalfUp(double value) {
  final double floor = value.floorToDouble();
  return value - floor >= 0.5 ? floor + 1 : floor;
}

/// Whole number on the line from [start] to [end] at [index] of [count] steps.
int _interpolate(int start, int end, int index, int count) {
  if (count <= 1) {
    return end;
  }
  return _roundHalfUp(start + (end - start) * index / (count - 1)).toInt();
}

double _estimatedOneRepMax(StrengthLift lift, ProgramInputs inputs) {
  final LiftResult result = inputs.lift(lift);
  final double body = lift.addsBodyWeight ? inputs.bodyWeightKg : 0;
  final double oneRepMax =
      (body + result.loadKg) * (1 + result.repetitions / 30) - body;
  return _roundHalfUp(oneRepMax * 2) / 2;
}

/// Nearest load the plates allow. An exact half goes down.
double _roundToPlates(double kg, double step) {
  final double steps = kg / step;
  final double lower = (steps + 1e-9).floorToDouble() * step;
  final double middle = lower + step / 2;
  if ((kg - middle).abs() < 1e-6) {
    return lower;
  }
  return _roundHalfUp(steps) * step;
}

/// Weekly steps from 80 % towards 90 % of the maximum.
final class _LoadProgression {
  factory _LoadProgression({
    required StrengthLift lift,
    required double oneRepMaxKg,
    required double bodyWeightKg,
  }) {
    final double body = lift.addsBodyWeight ? bodyWeightKg : 0;
    double share(double part) {
      return _roundToPlates(
        part * (body + oneRepMaxKg) - body,
        lift.plateStepKg,
      );
    }

    final double start = math.max(0, share(0.8));
    return _LoadProgression._(
      startKg: start,
      capKg: math.max(start, share(0.9)),
      stepKg: lift.weeklyStepKg,
    );
  }

  const _LoadProgression._({
    required this.startKg,
    required this.capKg,
    required this.stepKg,
  });

  final double startKg;
  final double capKg;
  final double stepKg;

  double after(int steps) => math.min(startKg + steps * stepKg, capKg);
}

List<StrengthWeek> _strengthWeeks({
  required Map<StrengthLift, _LoadProgression> progressions,
  required int weekCount,
  required int strengthPhaseWeeks,
}) {
  final List<StrengthWeek> weeks = <StrengthWeek>[];
  var steps = 0;
  for (var index = 0; index < weekCount; index++) {
    final bool isStrengthPhase = index < strengthPhaseWeeks;
    final bool isDeload =
        isStrengthPhase && (index + 1) % _deloadEveryWeeks == 0;
    // A deload repeats the load of the week before it.
    final int usedSteps = isDeload ? math.max(steps - 1, 0) : steps;
    weeks.add(
      StrengthWeek(
        week: index + 1,
        isStrengthPhase: isStrengthPhase,
        isDeload: isDeload,
        loadsKg: progressions.map(
          (StrengthLift lift, _LoadProgression progression) =>
              MapEntry<StrengthLift, double>(
                lift,
                progression.after(usedSteps),
              ),
        ),
      ),
    );
    if (!isDeload) {
      steps++;
    }
  }
  return weeks;
}

GoldEmomLoads _goldLoads(Sex sex) => switch (sex) {
  Sex.male => const GoldEmomLoads(
    plateKg: 10,
    dumbbellKg: 15,
    kettlebellKg: 32,
    barbellKg: 50,
  ),
  Sex.female => const GoldEmomLoads(
    plateKg: 10,
    dumbbellKg: 10,
    kettlebellKg: 24,
    barbellKg: 30,
  ),
};

List<ComplexWeek> _complexWeeks(ProgramInputs inputs, int weekCount) {
  final List<List<ProgramExercise>> exercises = _exercisePlan(weekCount);
  final List<int> simulationSeconds = _simulationSeconds(weekCount);
  final List<EmomWeek> emom = _emomWeeks(inputs, exercises);
  return <ComplexWeek>[
    for (var index = 0; index < weekCount; index++)
      ComplexWeek(
        week: index + 1,
        exercises: exercises[index],
        simulationWork: Duration(seconds: simulationSeconds[index]),
        emom: emom[index],
        speedFitRepetitions: <int>[
          _interpolate(6, 10, index, weekCount),
          _interpolate(5, 8, index, weekCount),
          _interpolate(4, 5, index, weekCount),
        ],
        sprint: _sprint(index, weekCount),
        tempo: _tempo(index, weekCount),
      ),
  ];
}

IntervalBlock _sprint(int index, int weekCount) {
  final int step = _interpolate(0, _sprintWindows.length - 1, index, weekCount);
  final int window = _sprintWindows[step];
  return IntervalBlock(
    window: Duration(seconds: window),
    work: const Duration(seconds: _sprintWorkSeconds),
    count: _sprintBlockSeconds ~/ window,
  );
}

IntervalBlock _tempo(int index, int weekCount) {
  final int step = _interpolate(0, _tempoWindows.length - 1, index, weekCount);
  final int window = _tempoWindows[step];
  return IntervalBlock(
    window: Duration(seconds: window),
    work: Duration(seconds: _tempoWork[step]),
    count: _tempoBlockSeconds ~/ window,
  );
}

/// Work time of the simulation: 1:00 growing to 2:00, held at the end. Under
/// eight weeks only the last week holds it.
List<int> _simulationSeconds(int weekCount) {
  if (weekCount == 4) {
    return const <int>[60, 75, 90, 120];
  }
  final int heldWeeks = weekCount >= 8 ? 2 : 1;
  final int growingWeeks = weekCount - heldWeeks;
  return <int>[
    for (var index = 0; index < growingWeeks; index++)
      _roundHalfUp((60 + (60 / growingWeeks) * index) / 5).toInt() * 5,
    for (var index = 0; index < heldWeeks; index++) 120,
  ];
}

List<EmomWeek> _emomWeeks(
  ProgramInputs inputs,
  List<List<ProgramExercise>> exercises,
) {
  final int weekCount = exercises.length;
  final int blockSteps = math.min(5, (weekCount - 1) ~/ 2);
  final Set<int> longerBlockWeeks = _longerBlockWeeks(weekCount, blockSteps);
  final int repetitionSteps = weekCount - 1 - blockSteps;
  final List<EmomWeek> weeks = <EmomWeek>[];
  var blockMinutes = 5;
  var repetitionStep = 0;
  for (var index = 0; index < weekCount; index++) {
    final EmomChange change;
    if (index == 0) {
      change = EmomChange.start;
    } else if (longerBlockWeeks.contains(index)) {
      change = EmomChange.longerBlock;
      blockMinutes++;
    } else {
      change = EmomChange.moreRepetitions;
      repetitionStep++;
    }
    weeks.add(
      EmomWeek(
        targets: <EmomTarget>[
          for (final ProgramExercise exercise in _emomOrder)
            if (exercises[index].contains(exercise))
              EmomTarget(
                exercise: exercise,
                repetitions: _emomRepetitions(
                  exercise,
                  inputs,
                  weekCount: weekCount,
                  step: repetitionStep,
                  stepCount: repetitionSteps + 1,
                ),
              ),
        ],
        blockMinutes: blockMinutes,
        change: change,
        addedExercise:
            index > 0 && exercises[index].length > exercises[index - 1].length,
      ),
    );
  }
  return weeks;
}

/// Week indexes where the block grows instead of the repetitions.
Set<int> _longerBlockWeeks(int weekCount, int blockSteps) {
  final Set<int> weeks = <int>{};
  var last = 0;
  for (var step = 1; step <= blockSteps; step++) {
    final int even = _roundHalfUp(
      step * (weekCount - 1) / (blockSteps + 1),
    ).toInt();
    last = math.max(last + 1, even);
    weeks.add(last);
  }
  return weeks;
}

int? _emomRepetitions(
  ProgramExercise exercise,
  ProgramInputs inputs, {
  required int weekCount,
  required int step,
  required int stepCount,
}) {
  // Silver and Bronze replace the burpee with a kettlebell lift done by feel.
  if (exercise == ProgramExercise.burpee &&
      inputs.level != StandardLevel.gold) {
    return null;
  }
  final int start = inputs.startRepetitions(exercise);
  final int end = exercise == ProgramExercise.lunge
      ? math.max(start, math.min(16, start * 2))
      // A typed start above the cap is held.
      : math.max(start, exercise.capEmom(start + weekCount ~/ 2));
  return _interpolate(start, end, step, stepCount);
}

/// Number of simulation exercises in each week: 3 to 5, then all six.
List<int> _exerciseCounts(int weekCount) {
  final int growingWeeks = weekCount - _fullSimulationWeeks;
  return <int>[
    for (var index = 0; index < growingWeeks; index++)
      _interpolate(3, 5, index, growingWeeks),
    for (var index = 0; index < _fullSimulationWeeks; index++)
      ProgramExercise.values.length,
  ];
}

/// Exercises of every week. Pull-ups are always in, the rest take turns, and
/// a shortened simulation has one leg exercise at most.
List<List<ProgramExercise>> _exercisePlan(int weekCount) {
  const List<List<ProgramExercise>> openingPairs = <List<ProgramExercise>>[
    <ProgramExercise>[ProgramExercise.squat, ProgramExercise.dip],
    <ProgramExercise>[ProgramExercise.lunge, ProgramExercise.legRaise],
    <ProgramExercise>[ProgramExercise.dip, ProgramExercise.burpee],
  ];
  final _ExerciseRotation rotation = _ExerciseRotation();
  final List<List<ProgramExercise>> plan = <List<ProgramExercise>>[];
  var threeExerciseWeeks = 0;
  var isFirstFourExerciseWeek = true;
  for (final int count in _exerciseCounts(weekCount)) {
    final List<ProgramExercise> exercises;
    switch (count) {
      case 3:
        exercises = <ProgramExercise>[
          ProgramExercise.pullUp,
          ...threeExerciseWeeks < openingPairs.length
              ? openingPairs[threeExerciseWeeks]
              : rotation.leastUsedPair(const <ProgramExercise>[
                  ProgramExercise.squat,
                  ProgramExercise.dip,
                  ProgramExercise.lunge,
                  ProgramExercise.legRaise,
                  ProgramExercise.burpee,
                ]),
        ];
        threeExerciseWeeks++;
      case 4:
        exercises = <ProgramExercise>[
          ProgramExercise.pullUp,
          if (isFirstFourExerciseWeek) ...const <ProgramExercise>[
            ProgramExercise.lunge,
            ProgramExercise.dip,
            ProgramExercise.burpee,
          ] else ...<ProgramExercise>[
            rotation.nextLegExercise,
            ...rotation.leastUsedPair(const <ProgramExercise>[
              ProgramExercise.dip,
              ProgramExercise.legRaise,
              ProgramExercise.burpee,
            ]),
          ],
        ];
        isFirstFourExerciseWeek = false;
      case 5:
        exercises = <ProgramExercise>[
          ProgramExercise.pullUp,
          rotation.nextLegExercise,
          ProgramExercise.dip,
          ProgramExercise.legRaise,
          ProgramExercise.burpee,
        ];
      default:
        exercises = ProgramExercise.values;
    }
    rotation.record(exercises);
    plan.add(exercises);
  }
  return plan;
}

/// Remembers what was used, so the next week can pick something else.
final class _ExerciseRotation {
  final Map<ProgramExercise, int> _uses = <ProgramExercise, int>{};
  final Map<ProgramExercise, int> _lastWeek = <ProgramExercise, int>{};
  ProgramExercise? _lastLegExercise;
  int _week = 0;

  ProgramExercise get nextLegExercise {
    return _lastLegExercise == ProgramExercise.squat
        ? ProgramExercise.lunge
        : ProgramExercise.squat;
  }

  /// Two least used [candidates], the longest unused first, with one leg
  /// exercise at most. Returned in competition order.
  List<ProgramExercise> leastUsedPair(List<ProgramExercise> candidates) {
    final List<ProgramExercise> sorted = candidates.toList()
      ..sort((ProgramExercise a, ProgramExercise b) {
        final int byUses = (_uses[a] ?? 0).compareTo(_uses[b] ?? 0);
        if (byUses != 0) {
          return byUses;
        }
        final int byWeek = (_lastWeek[a] ?? -1).compareTo(_lastWeek[b] ?? -1);
        return byWeek != 0 ? byWeek : a.index.compareTo(b.index);
      });
    final List<ProgramExercise> picked = <ProgramExercise>[];
    for (final ProgramExercise exercise in sorted) {
      if (picked.length == 2) {
        break;
      }
      final bool hasLegExercise = picked.any(
        (ProgramExercise item) => item.isLegExercise,
      );
      if (!(exercise.isLegExercise && hasLegExercise)) {
        picked.add(exercise);
      }
    }
    return picked..sort(
      (ProgramExercise a, ProgramExercise b) => a.index.compareTo(b.index),
    );
  }

  void record(List<ProgramExercise> exercises) {
    for (final ProgramExercise exercise in exercises) {
      _uses[exercise] = (_uses[exercise] ?? 0) + 1;
      _lastWeek[exercise] = _week;
      if (exercise.isLegExercise) {
        _lastLegExercise = exercise;
      }
    }
    _week++;
  }
}
