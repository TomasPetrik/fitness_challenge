import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/speed_fit_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';

const int _deloadSets = 2;

/// Work and rest of the whole test: six exercises in 22 minutes.
const Duration _testWork = Duration(minutes: 2);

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
  final StrengthWeek strength = schedule.strengthWeekOf(week);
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
            MapEntry<StandardMove, double>(strengthMoveOf(lift), kg),
      ),
    ),
  );
  final ComplexWeek? complex = schedule.complexWeekOf(week);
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

/// Setups of the trainings for one day of the plan.
///
/// The first day of a week sets every training. Later days of the same week
/// set only their own [parts], so a setup the athlete changed by hand lasts
/// until the end of the week.
TrainingPlans programDayPlans({
  required ProgramSchedule schedule,
  required StandardLevel level,
  required int week,
  required List<ProgramPart> parts,
  required bool isNewWeek,
  required TrainingPlans current,
  required DateTime now,
}) {
  final StrengthProgramLoads? loads = current.strength?.program;
  final TrainingPlans plans = programWeekPlans(
    schedule: schedule,
    level: level,
    week: week,
    current: current,
    // A load lifted earlier this week stays newer than the plan.
    now: isNewWeek || loads == null || loads.week != week ? now : loads.setAt,
  );
  final ProgramPart? strength = _firstWhere(
    parts,
    (ProgramPart part) => part.isStrength,
  );
  final ProgramPart? emom = _firstWhere(
    parts,
    (ProgramPart part) => part.isEmom,
  );
  final ProgramPart? cardio = _firstWhere(
    parts,
    (ProgramPart part) => part.cardioMode != null,
  );
  bool isSet(TrainingKind kind) {
    return isNewWeek ||
        parts.any((ProgramPart part) => part.kindFor(level) == kind);
  }

  return TrainingPlans(
    strength: isSet(TrainingKind.strength)
        ? _strengthFor(strength, plans.strength!, week)
        : null,
    emom: isSet(TrainingKind.emom) ? _emomFor(emom, plans.emom) : null,
    cardio: isSet(TrainingKind.cardio)
        ? _cardioFor(cardio, plans.cardio ?? current.cardio)
        : null,
    speedFit: isSet(TrainingKind.speedFit) ? plans.speedFit : null,
    intervals: isSet(level.kind)
        ? _intervalsFor(parts, plans.intervals, level)
        : const <TrainingKind, IntervalPlan>{},
  );
}

ProgramPart? _firstWhere(
  List<ProgramPart> parts,
  bool Function(ProgramPart part) test,
) {
  for (final ProgramPart part in parts) {
    if (test(part)) {
      return part;
    }
  }
  return null;
}

/// An odd number of sets or minutes rounds up.
int _half(int count) => (count + 1) ~/ 2;

/// Strength B squats instead of the deadlift, strength C every other week.
bool usesSquat(ProgramPart? part, int week) {
  return part == ProgramPart.strengthB ||
      part == ProgramPart.strengthC && week.isEven;
}

StrengthPlan _strengthFor(ProgramPart? part, StrengthPlan plan, int week) {
  final bool squat = usesSquat(part, week);
  return StrengthPlan(
    third: squat ? StandardMove.strengthSquat : plan.third,
    sets: part == ProgramPart.halfStrength ? _half(plan.sets) : plan.sets,
    setLength: plan.setLength,
    setRest: plan.setRest,
    exerciseRest: plan.exerciseRest,
    program: plan.program,
  );
}

EmomPlan? _emomFor(ProgramPart? part, EmomPlan? plan) {
  if (plan == null) {
    return null;
  }
  int minutes(int planned) =>
      part == ProgramPart.halfEmom ? _half(planned) : planned;
  return EmomPlan(
    level: plan.level,
    slots: <EmomSlot>[
      for (final EmomSlot slot in plan.slots)
        slot.copyWith(emoms: minutes(slot.emoms)),
    ],
    exerciseBreak: plan.exerciseBreak,
  );
}

/// The test before a competition has all exercises and the full time, also
/// when the simulation of that week is shorter.
Map<TrainingKind, IntervalPlan> _intervalsFor(
  List<ProgramPart> parts,
  Map<TrainingKind, IntervalPlan> planned,
  StandardLevel level,
) {
  return parts.contains(ProgramPart.competitionTest)
      ? <TrainingKind, IntervalPlan>{
          level.kind: IntervalPlan(
            work: _testWork,
            rest: _testWork,
            rounds: level.moves.length,
            moves: level.moves,
          ),
        }
      : planned;
}

const Duration _longTempoBlock = Duration(minutes: 40);
const int _minutesBeforeCompetition = 30;

/// The cardio screen opens on the type the day asks for.
CardioSetup? _cardioFor(ProgramPart? part, CardioSetup? setup) {
  if (part == null) {
    return setup;
  }
  final CardioSetup cardio = (setup ?? CardioSetup.standard()).copyWith(
    mode: part.cardioMode,
  );
  return switch (part) {
    ProgramPart.longTempo => cardio.copyWith(
      steady: cardio.steady.copyWith(
        rounds: cardio.steady.roundsIn(_longTempoBlock),
      ),
    ),
    ProgramPart.mobilityCardio => cardio.copyWith(
      zone: cardio.zone.copyWith(minutes: _minutesBeforeCompetition),
    ),
    _ => cardio,
  };
}

CardioIntervals _intervals(CardioIntervals current, IntervalBlock block) {
  return current.copyWith(
    work: block.work,
    window: block.window,
    rounds: block.count,
  );
}

/// The exercise of the trainings that does [lift].
StandardMove strengthMoveOf(StrengthLift lift) => switch (lift) {
  StrengthLift.pullUp => StandardMove.strengthChin,
  StrengthLift.dip => StandardMove.strengthDip,
  StrengthLift.deadlift => StandardMove.strengthDeadlift,
  StrengthLift.squat => StandardMove.strengthSquat,
};
