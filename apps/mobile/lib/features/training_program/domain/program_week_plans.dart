import 'dart:math' as math;

import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/speed_fit_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';

const int _deloadSets = 2;

/// Null in the strength phase, which has strength and light cardio only.
ComplexWeek? complexWeekOf(ProgramSchedule schedule, int week) {
  final int index = week - 1 - schedule.strengthPhaseWeeks;
  return index < 0 ? null : schedule.complexWeeks[index];
}

/// Week the athlete should be in: the last one set, moved on by the full weeks
/// that have passed since.
int suggestedProgramWeek({
  required StrengthProgramLoads? last,
  required int weekCount,
  required DateTime now,
}) {
  if (last == null) {
    return 1;
  }
  final int passed = math.max(0, now.difference(last.setAt).inDays ~/ 7);
  return (last.week + passed).clamp(1, weekCount);
}

/// When the preparation with [last] started. Only the last set week is saved,
/// so earlier weeks count as seven days each.
DateTime programStartedAt(StrengthProgramLoads last) {
  return last.setAt.subtract(Duration(days: (last.week - 1) * 7));
}

/// Setups of the trainings for one [week] of the whole preparation.
///
/// What the program does not decide stays as in [current]: the cardio
/// activity, light cardio, and the EMOM break.
TrainingPlans programWeekPlans({
  required ProgramSchedule schedule,
  required StandardLevel level,
  required int week,
  required TrainingPlans current,
  required DateTime now,
}) {
  final StrengthWeek strength = schedule.strengthWeeks[week - 1];
  final StrengthPlan strengthPlan = StrengthPlan(
    third: StandardMove.strengthDeadlift,
    sets: strength.isDeload ? _deloadSets : StrengthPlan.defaultSets,
    setLength: StrengthPlan.defaultSetLength,
    setRest: StrengthPlan.defaultRest,
    exerciseRest: StrengthPlan.defaultRest,
    program: StrengthProgramLoads(
      week: week,
      setAt: now,
      loadsKg: strength.loadsKg.map(
        (StrengthLift lift, double kg) =>
            MapEntry<StandardMove, double>(_strengthMove(lift), kg),
      ),
    ),
  );
  final ComplexWeek? complex = complexWeekOf(schedule, week);
  if (complex == null) {
    return TrainingPlans(strength: strengthPlan);
  }
  final CardioSetup cardio = current.cardio ?? CardioSetup.standard();
  return TrainingPlans(
    strength: strengthPlan,
    emom: EmomPlan(
      level: level,
      slots: <EmomSlot>[
        for (final EmomTarget target in complex.emom.targets)
          EmomSlot(
            move: target.exercise.moveFor(level),
            emoms: complex.emom.blockMinutes,
            repetitions: target.repetitions,
          ),
      ],
      exerciseBreak: current.emom?.exerciseBreak ?? Duration.zero,
    ),
    cardio: cardio.copyWith(
      sprint: _intervals(cardio.sprint, complex.sprint),
      steady: _intervals(cardio.steady, complex.tempo),
    ),
    speedFit: SpeedFitPlan(repetitions: complex.speedFitRepetitions),
    intervals: <TrainingKind, IntervalPlan>{
      level.kind: IntervalPlan(
        work: complex.simulationWork,
        rest: complex.simulationWork,
        rounds: complex.exercises.length,
        moves: <StandardMove>[
          for (final ProgramExercise exercise in complex.exercises)
            exercise.moveFor(level),
        ],
      ),
    },
  );
}

CardioIntervals _intervals(CardioIntervals current, IntervalBlock block) {
  return current.copyWith(
    work: block.work,
    window: block.window,
    rounds: block.count,
  );
}

StandardMove _strengthMove(StrengthLift lift) => switch (lift) {
  StrengthLift.pullUp => StandardMove.strengthChin,
  StrengthLift.dip => StandardMove.strengthDip,
  StrengthLift.deadlift => StandardMove.strengthDeadlift,
  StrengthLift.squat => StandardMove.strengthSquat,
};
