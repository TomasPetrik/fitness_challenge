import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

/// Order of the EMOM fields in the fixture.
const List<ProgramExercise> _emomFields = <ProgramExercise>[
  ProgramExercise.pullUp,
  ProgramExercise.dip,
  ProgramExercise.burpee,
  ProgramExercise.squat,
  ProgramExercise.legRaise,
  ProgramExercise.lunge,
];

final DateTime _start = DateTime(2027, 1, 4);

void main() {
  final Map<String, Object?> fixture =
      jsonDecode(
            File('test/fixtures/program_calculator.json').readAsStringSync(),
          )
          as Map<String, Object?>;
  final List<Map<String, Object?>> cases = (fixture['cases']! as List<Object?>)
      .cast<Map<String, Object?>>();

  test('the fixture covers every length, level, and entry mode', () {
    final Set<String> covered = <String>{
      for (final Map<String, Object?> item in cases)
        if (item['inputs'] case final Map<String, Object?> inputs)
          '${inputs['totalMonths']! as num} ${inputs['level']} ${inputs['fromTest']}',
    };
    for (var months = 1; months <= 12; months++) {
      for (final StandardLevel level in StandardLevel.values) {
        expect(covered, contains('$months ${level.name} true'));
        expect(covered, contains('$months ${level.name} false'));
      }
    }
  });

  test('calculateProgram gives the same numbers as the HTML', () {
    for (final Map<String, Object?> item in cases) {
      final Map<String, Object?> raw = item['inputs']! as Map<String, Object?>;
      final ProgramInputs inputs = _inputs(raw);
      final ProgramSchedule schedule = calculateProgram(inputs, start: _start);
      expect(
        _encode(inputs, schedule),
        item['expected'],
        reason: jsonEncode(raw),
      );
    }
  });

  test('defaults and limits match the HTML form', () {
    expect(
      const ProgramInputs(),
      _inputs(fixture['defaults']! as Map<String, Object?>),
    );
    expect(fixture['enduranceTestLimits'], <List<int>>[
      for (final ProgramExercise _ in _emomFields)
        <int>[1, ProgramExercise.maximumTestResult],
    ]);
    expect(
      fixture['testRepsLimits'],
      List<List<int>>.filled(StrengthLift.values.length, <int>[
        1,
        LiftResult.maximumRepetitions,
      ]),
    );
    expect(fixture['totalMonthsLimits'], <int>[
      ProgramInputs.minimumLongMonths,
      ProgramInputs.maximumLongMonths,
    ]);
    expect(fixture['minimumBodyWeightKg'], ProgramInputs.minimumBodyWeightKg);
  });
}

ProgramInputs _inputs(Map<String, Object?> raw) {
  final num length = raw['totalMonths']! as num;
  final int months = length.floor();
  final List<num> loads = (raw['maxKg']! as List<Object?>).cast<num>();
  final List<int> repetitions = (raw['testReps']! as List<Object?>).cast<int>();
  final List<int> tests = (raw['enduranceTests']! as List<Object?>).cast<int>();
  final List<int?> verified = (raw['verifiedStarts']! as List<Object?>)
      .cast<int?>();
  final ProgramInputs inputs = ProgramInputs(
    length: PreparationLength.values[months < 4 ? months - 1 : 3],
    longPreparationMonths: months < 4 ? 4 : months,
    endDate: length == months
        ? null
        : ProgramPeriod.weeks(_start, (length * 4).round()).end,
    level: StandardLevel.values.byName(raw['level']! as String),
    sex: Sex.values.byName(raw['sex']! as String),
    bodyWeightKg: (raw['bodyWeightKg']! as num).toDouble(),
    maxEntryMode: raw['fromTest']! as bool
        ? MaxEntryMode.repetitionTest
        : MaxEntryMode.oneRepMax,
    lifts: <StrengthLift, LiftResult>{
      for (final StrengthLift lift in StrengthLift.values)
        lift: LiftResult(
          loadKg: loads[lift.index].toDouble(),
          repetitions: repetitions[lift.index],
        ),
    },
    enduranceTests: <ProgramExercise, int>{
      for (var index = 0; index < _emomFields.length; index++)
        _emomFields[index]: tests[index],
    },
  );
  // The HTML ignores a verified count that is not lower. The app takes any.
  return inputs.copyWith(
    verifiedStarts: <ProgramExercise, int>{
      for (final (int index, ProgramExercise exercise) in _emomFields.indexed)
        if (verified[index] case final int count
            when count < inputs.calculatedStart(exercise))
          exercise: count,
    },
  );
}

/// The schedule in the shape the generator writes.
Map<String, Object?> _encode(ProgramInputs raw, ProgramSchedule schedule) {
  final GoldEmomLoads? loads = schedule.goldLoads;
  final ProgramInputs inputs = raw.normalized();
  return <String, Object?>{
    'emomStart': <int?>[
      for (final ProgramExercise exercise in _emomFields)
        exercise == ProgramExercise.burpee && inputs.level != StandardLevel.gold
            ? null
            : inputs.startRepetitions(exercise),
    ],
    'oneRepMax': <double?>[
      for (final StrengthLift lift in StrengthLift.values)
        schedule.estimatedOneRepMaxKg[lift],
    ],
    'strength': <Object?>[
      for (final StrengthWeek week in schedule.strengthWeeks)
        <Object?>[
          week.week,
          week.isStrengthPhase,
          week.isDeload,
          week.loadsKg.values.toList(),
        ],
    ],
    'goldLoads': loads == null
        ? null
        : <int>[
            loads.plateKg,
            loads.dumbbellKg,
            loads.kettlebellKg,
            loads.barbellKg,
          ],
    'complex': <Object?>[
      for (final ComplexWeek week in schedule.complexWeeks)
        <String, Object?>{
          'week': week.week,
          'exercises': <String>[
            for (final ProgramExercise item in week.exercises) item.name,
          ],
          'exerciseCount': week.exercises.length,
          'workSeconds': week.simulationWork.inSeconds,
          'emom': <Object?>[
            for (final EmomTarget target in week.emom.targets)
              <Object?>[target.exercise.name, target.repetitions],
          ],
          'blockMinutes': week.emom.blockMinutes,
          'totalMinutes': week.emom.totalMinutes,
          'change': switch (week.emom.change) {
            EmomChange.start => 'start',
            EmomChange.longerBlock => 'longerBlock',
            EmomChange.moreRepetitions => 'moreReps',
          },
          'addedExercise': week.emom.addedExercise,
          'speedFit': week.speedFitRepetitions,
          'sprint': _interval(week.sprint),
          'tempo': _interval(week.tempo),
        },
    ],
  };
}

List<int> _interval(IntervalBlock block) => <int>[
  block.window.inSeconds,
  block.work.inSeconds,
  block.rest.inSeconds,
  block.count,
];
