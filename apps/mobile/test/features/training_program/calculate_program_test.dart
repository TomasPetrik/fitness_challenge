import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('two months give eight weeks without squat', () {
    final ProgramSchedule schedule = calculateProgram(const ProgramInputs());

    expect(schedule.strengthWeeks, hasLength(8));
    expect(schedule.complexWeeks, hasLength(8));
    expect(schedule.lifts, isNot(contains(StrengthLift.squat)));
    expect(schedule.strengthWeeks[4].loadsKg.values, <double>[
      21.25,
      57.5,
      155,
    ]);
    expect(schedule.complexWeeks[4].emom.blockMinutes, 7);
    expect(
      schedule.complexWeeks[4].simulationWork,
      const Duration(minutes: 1, seconds: 40),
    );
  });

  test('five months start with a strength phase that includes squat', () {
    final ProgramSchedule schedule = calculateProgram(
      const ProgramInputs(
        length: PreparationLength.fourMonthsOrMore,
        longPreparationMonths: 5,
      ),
    );

    expect(schedule.strengthPhaseWeeks, 8);
    expect(schedule.strengthWeeks, hasLength(20));
    expect(schedule.complexWeeks, hasLength(12));
    final StrengthWeek deload = schedule.strengthWeeks[3];
    expect(deload.isDeload, isTrue);
    expect(deload.loadsKg.values, <double>[18.75, 52.5, 150, 132.5]);
  });

  test('a repetition test is turned into 1RM', () {
    final ProgramSchedule schedule = calculateProgram(
      const ProgramInputs(
        maxEntryMode: MaxEntryMode.repetitionTest,
        lifts: <StrengthLift, LiftResult>{
          StrengthLift.pullUp: LiftResult(loadKg: 20),
          StrengthLift.dip: LiftResult(loadKg: 40),
          StrengthLift.deadlift: LiftResult(loadKg: 150),
        },
      ),
    );

    expect(schedule.estimatedOneRepMaxKg, <StrengthLift, double>{
      StrengthLift.pullUp: 36.5,
      StrengthLift.dip: 60,
      StrengthLift.deadlift: 175,
    });
  });

  test('values outside the form limits are pulled back', () {
    final ProgramInputs inputs = const ProgramInputs(
      longPreparationMonths: 40,
      bodyWeightKg: 8,
      lifts: <StrengthLift, LiftResult>{
        StrengthLift.pullUp: LiftResult(loadKg: -5, repetitions: 99),
        StrengthLift.dip: LiftResult(loadKg: double.nan, repetitions: 0),
      },
      enduranceTests: <ProgramExercise, int>{
        ProgramExercise.lunge: 200,
        ProgramExercise.dip: 0,
      },
    ).normalized();

    expect(inputs.longPreparationMonths, 12);
    expect(inputs.bodyWeightKg, 30);
    expect(
      inputs.lift(StrengthLift.pullUp),
      const LiftResult(loadKg: 0, repetitions: 10),
    );
    expect(
      inputs.lift(StrengthLift.dip),
      const LiftResult(loadKg: 0, repetitions: 1),
    );
    expect(inputs.testResult(ProgramExercise.lunge), 99);
    expect(inputs.testResult(ProgramExercise.dip), 1);
  });

  test('the EMOM start follows table 2.2.2 B', () {
    int start(ProgramExercise exercise, int result) => const ProgramInputs()
        .withTestResult(exercise, result)
        .startRepetitions(exercise);

    // The example table of the chapter.
    expect(start(ProgramExercise.pullUp, 9), 3);
    expect(start(ProgramExercise.squat, 30), 10);
    expect(start(ProgramExercise.dip, 15), 5);
    expect(start(ProgramExercise.lunge, 24), 8);
    expect(start(ProgramExercise.legRaise, 20), 5);
    expect(start(ProgramExercise.burpee, 16), 4);
    // Rounded down, at least one.
    expect(start(ProgramExercise.pullUp, 11), 3);
    expect(start(ProgramExercise.burpee, 19), 4);
    expect(start(ProgramExercise.pullUp, 2), 1);
  });

  test('30 pull-ups start the EMOM at 10 and no target ever drops', () {
    final ProgramSchedule schedule = calculateProgram(
      const ProgramInputs(
        enduranceTests: <ProgramExercise, int>{
          ProgramExercise.pullUp: 30,
          ProgramExercise.burpee: 40,
          ProgramExercise.lunge: 60,
        },
      ),
    );

    expect(schedule.complexWeeks.first.emom.targets.first.repetitions, 10);
    final Map<ProgramExercise, int> last = <ProgramExercise, int>{};
    for (final ComplexWeek week in schedule.complexWeeks) {
      for (final EmomTarget target in week.emom.targets) {
        final int repetitions = target.repetitions!;
        expect(repetitions, greaterThanOrEqualTo(last[target.exercise] ?? 0));
        last[target.exercise] = repetitions;
      }
    }
    expect(last[ProgramExercise.burpee], 5);
    expect(last[ProgramExercise.lunge], 20);
  });

  test('a typed count replaces the EMOM start', () {
    const ProgramInputs inputs = ProgramInputs(
      enduranceTests: <ProgramExercise, int>{ProgramExercise.pullUp: 30},
    );
    int start(int? verified) => inputs
        .withVerifiedStart(ProgramExercise.pullUp, verified)
        .startRepetitions(ProgramExercise.pullUp);

    expect(start(8), 8);
    expect(start(14), 14);
    expect(start(0), 10);
    expect(
      inputs.withVerifiedStart(ProgramExercise.pullUp, 10).verifiedStarts,
      isEmpty,
    );
    expect(start(null), 10);
  });

  test('burpees typed above five hold their count', () {
    final ProgramSchedule schedule = calculateProgram(
      const ProgramInputs().withVerifiedStart(ProgramExercise.burpee, 7),
    );
    final Set<int?> repetitions = <int?>{
      for (final ComplexWeek week in schedule.complexWeeks)
        for (final EmomTarget target in week.emom.targets)
          if (target.exercise == ProgramExercise.burpee) target.repetitions,
    };

    expect(repetitions, <int>{7});
  });

  test('squats grow from the start and burpees stop at five', () {
    final ProgramSchedule schedule = calculateProgram(
      const ProgramInputs(
        enduranceTests: <ProgramExercise, int>{
          ProgramExercise.squat: 9,
          ProgramExercise.burpee: 24,
        },
      ),
    );
    int? last(ProgramExercise exercise) => schedule
        .complexWeeks
        .last
        .emom
        .targets
        .firstWhere((EmomTarget target) => target.exercise == exercise)
        .repetitions;

    expect(last(ProgramExercise.squat), 7);
    expect(last(ProgramExercise.burpee), 5);
    for (final ComplexWeek week in schedule.complexWeeks) {
      for (final EmomTarget target in week.emom.targets) {
        if (target.exercise == ProgramExercise.burpee) {
          expect(target.repetitions, 5);
        }
      }
    }
  });

  test('exercises follow the order of the app standards', () {
    for (final StandardLevel level in StandardLevel.values) {
      expect(<StandardMove>[
        for (final ProgramExercise exercise in ProgramExercise.values)
          exercise.moveFor(level),
      ], level.moves);
    }
    expect(
      ProgramExercise.burpee.moveFor(StandardLevel.gold),
      StandardMove.goldBurpee,
    );
  });
}
