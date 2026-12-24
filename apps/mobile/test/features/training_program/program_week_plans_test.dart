import 'dart:convert';

import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_planned_load.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _setAt = DateTime(2026, 12, 24, 10);

TrainingPlans _week(
  ProgramInputs inputs,
  int week, {
  TrainingPlans current = const TrainingPlans(),
}) {
  return programWeekPlans(
    schedule: calculateProgram(inputs),
    level: inputs.level,
    week: week,
    current: current,
    now: _setAt,
  );
}

/// The way the plans travel to the phone storage and to the server.
TrainingPlans _stored(TrainingPlans plans) {
  return TrainingPlans.fromApi(jsonDecode(jsonEncode(plans.toJson())));
}

SavedTraining _strength(
  DateTime startedAt,
  List<String> weights, {
  StandardMove third = StandardMove.strengthDeadlift,
}) {
  return SavedTraining(
    id: '$startedAt',
    startedAt: startedAt,
    endedAt: startedAt.add(const Duration(hours: 1)),
    samples: const [],
    kind: TrainingKind.strength,
    exerciseWeights: weights,
    exerciseMoves: <String>['strengthChin', 'strengthDip', third.name],
  );
}

void main() {
  test('the first week sets every training and survives storage', () {
    final TrainingPlans plans = _stored(_week(const ProgramInputs(), 1));

    expect(plans.strength?.sets, 5);
    expect(plans.strength?.program?.week, 1);
    expect(plans.strength?.program?.setAt, _setAt);
    expect(plans.strength?.program?.loadsKg, <StandardMove, double>{
      StandardMove.strengthChin: 16.25,
      StandardMove.strengthDip: 47.5,
      StandardMove.strengthDeadlift: 145,
    });
    expect(
      <Object?>[
        for (final slot in plans.emom!.slots)
          (slot.move, slot.emoms, slot.repetitions),
      ],
      <Object?>[
        (StandardMove.goldChin, 5, 3),
        (StandardMove.goldDips, 5, 5),
        (StandardMove.goldSquatPull, 5, 10),
      ],
    );
    final IntervalPlan simulation = plans.intervals[TrainingKind.gold]!;
    expect(simulation.work, const Duration(minutes: 1));
    expect(simulation.rest, const Duration(minutes: 1));
    expect(simulation.moves, const <StandardMove>[
      StandardMove.goldChin,
      StandardMove.goldSquatPull,
      StandardMove.goldDips,
    ]);
    expect(plans.cardio?.sprint.window, const Duration(minutes: 3));
    expect(plans.cardio?.sprint.rounds, 5);
    expect(plans.cardio?.steady.work, const Duration(seconds: 15));
    expect(plans.cardio?.steady.rounds, 10);
    expect(plans.speedFit?.repetitions, <int>[6, 5, 4]);
  });

  test('every week of every length survives storage unchanged', () {
    for (final StandardLevel level in StandardLevel.values) {
      for (var months = 1; months <= 12; months++) {
        final ProgramInputs inputs = ProgramInputs(
          level: level,
          length: PreparationLength.values[months < 4 ? months - 1 : 3],
          longPreparationMonths: months < 4 ? 4 : months,
        );
        for (var week = 1; week <= months * 4; week++) {
          final TrainingPlans plans = _week(inputs, week);
          expect(_stored(plans).toJson(), plans.toJson());
        }
      }
    }
  });

  test('the activity, light cardio, and opened type stay', () {
    final TrainingPlans current = TrainingPlans(
      cardio: CardioSetup.standard(modality: CardioModality.rowing).copyWith(
        mode: CardioMode.zone2,
        zone: const CardioZone(minutes: 60, modality: CardioModality.running),
      ),
    );
    final CardioSetup cardio = _week(
      const ProgramInputs(),
      8,
      current: current,
    ).cardio!;

    expect(cardio.mode, CardioMode.zone2);
    expect(cardio.zone.minutes, 60);
    expect(cardio.sprint.modality, CardioModality.rowing);
    expect(cardio.sprint.window, const Duration(minutes: 2));
    expect(cardio.steady.work, const Duration(seconds: 30));
    expect(cardio.steady.rounds, 15);
  });

  test('the strength phase sets strength only and a deload has two sets', () {
    const ProgramInputs inputs = ProgramInputs(
      length: PreparationLength.fourMonthsOrMore,
    );
    final TrainingPlans deload = _week(inputs, 4);
    expect(deload.strength?.sets, 2);
    expect(
      deload.strength?.program?.loadsKg,
      contains(StandardMove.strengthSquat),
    );
    expect(deload.emom, isNull);
    expect(deload.cardio, isNull);
    expect(deload.speedFit, isNull);
    expect(deload.intervals, isEmpty);

    final TrainingPlans complex = _week(inputs, 5);
    expect(complex.strength?.sets, 5);
    expect(complex.emom?.slots.first.emoms, 5);
  });

  test('silver leaves the lift done by feel without a count', () {
    final TrainingPlans plans = _week(
      const ProgramInputs(level: StandardLevel.silver),
      8,
    );
    expect(plans.intervals.keys, <TrainingKind>[TrainingKind.silver]);
    expect(
      plans.emom!.slots
          .firstWhere((slot) => slot.move == StandardMove.silverSnatch)
          .repetitions,
      isNull,
    );
  });

  test('the next week follows from the time passed', () {
    int suggested(int days, {int week = 3}) => suggestedProgramWeek(
      last: StrengthProgramLoads(
        week: week,
        setAt: _setAt,
        loadsKg: const <StandardMove, double>{},
      ),
      weekCount: 8,
      now: _setAt.add(Duration(days: days)),
    );

    expect(suggestedProgramWeek(last: null, weekCount: 8, now: _setAt), 1);
    expect(suggested(6), 3);
    expect(suggested(7), 4);
    expect(suggested(300), 8);
    expect(suggested(0, week: 40), 8);
    expect(suggested(-30), 3);
  });

  group('warm-up load', () {
    final StrengthPlan plan = _week(const ProgramInputs(), 1).strength!;
    final SavedTraining before = _strength(
      _setAt.subtract(const Duration(days: 2)),
      <String>['10 kg', '30 kg', '120 kg'],
    );

    test('comes from the program over an older training', () {
      expect(
        strengthPlannedLoads(plan: plan, history: <SavedTraining>[before]),
        <int, double>{0: 16.25, 1: 47.5, 2: 145},
      );
    });

    test('comes from a newer training, lift by lift', () {
      final SavedTraining after = _strength(
        _setAt.add(const Duration(days: 1)),
        <String>['17,5 kg', '', '150 kg'],
        third: StandardMove.strengthSquat,
      );
      expect(
        strengthPlannedLoads(
          plan: plan,
          history: <SavedTraining>[before, after],
        ),
        <int, double>{0: 17.5, 1: 47.5, 2: 145},
      );
    });

    test('comes from the last training without a program', () {
      expect(
        strengthPlannedLoads(
          plan: StrengthPlan.standard(),
          history: <SavedTraining>[before],
        ),
        <int, double>{0: 10, 1: 30, 2: 120},
      );
    });
  });
}
