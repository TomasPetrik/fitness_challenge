import 'dart:math' as math;

import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';

/// Calculated plan: numbers and exercise ids, no texts.
final class ProgramSchedule {
  const ProgramSchedule({
    required this.estimatedOneRepMaxKg,
    required this.strengthPhaseWeeks,
    required this.strengthWeeks,
    required this.complexWeeks,
    required this.goldLoads,
  });

  /// A month of the plan is always four weeks.
  static const int weeksPerMonth = 4;

  /// Filled only when the maximums come from a repetition test.
  final Map<StrengthLift, double> estimatedOneRepMaxKg;

  /// Weeks with strength only, before the complex phase. Zero under 4 months.
  final int strengthPhaseWeeks;

  /// Strength of the whole preparation.
  final List<StrengthWeek> strengthWeeks;

  /// EMOM, simulation, SpeedFIT, and cardio. Numbered from 1 inside the phase.
  final List<ComplexWeek> complexWeeks;

  /// Null for Silver and Bronze, where the loads follow the level rules.
  final GoldEmomLoads? goldLoads;

  /// Numbers of a calendar week. The few days after the last whole week
  /// repeat it.
  StrengthWeek strengthWeekOf(int week) =>
      strengthWeeks[math.min(week, strengthWeeks.length) - 1];

  /// Null in the strength phase, which has strength and light cardio only.
  ComplexWeek? complexWeekOf(int week) {
    final int index =
        math.min(week, strengthWeeks.length) - 1 - strengthPhaseWeeks;
    return index < 0 ? null : complexWeeks[index];
  }

  /// Lifts of the strength table, in column order.
  Iterable<StrengthLift> get lifts => strengthWeeks.first.loadsKg.keys;
}

final class StrengthWeek {
  const StrengthWeek({
    required this.week,
    required this.isStrengthPhase,
    required this.isDeload,
    required this.loadsKg,
  });

  final int week;
  final bool isStrengthPhase;
  final bool isDeload;
  final Map<StrengthLift, double> loadsKg;
}

final class ComplexWeek {
  const ComplexWeek({
    required this.week,
    required this.exercises,
    required this.simulationWork,
    required this.emom,
    required this.speedFitRepetitions,
    required this.sprint,
    required this.tempo,
  });

  final int week;

  /// Simulation exercises in competition order.
  final List<ProgramExercise> exercises;

  /// The rest between exercises is equally long.
  final Duration simulationWork;
  final EmomWeek emom;

  /// Repetitions at each stop, one number for each of the three attempts.
  final List<int> speedFitRepetitions;
  final IntervalBlock sprint;
  final IntervalBlock tempo;
}

/// The one thing that grew against the previous week.
enum EmomChange { start, longerBlock, moreRepetitions }

final class EmomWeek {
  const EmomWeek({
    required this.targets,
    required this.blockMinutes,
    required this.change,
    required this.addedExercise,
  });

  /// The same exercises as the simulation, in EMOM order.
  final List<EmomTarget> targets;

  /// Minutes spent on each exercise.
  final int blockMinutes;
  final EmomChange change;

  /// The week has more exercises than the previous one.
  final bool addedExercise;

  int get totalMinutes => targets.length * blockMinutes;
}

final class EmomTarget {
  const EmomTarget({required this.exercise, required this.repetitions});

  final ProgramExercise exercise;

  /// Repetitions a minute. Null means as many as the athlete manages.
  final int? repetitions;
}

/// Repeated window with the work at its end.
final class IntervalBlock {
  const IntervalBlock({
    required this.window,
    required this.work,
    required this.count,
  });

  final Duration window;
  final Duration work;
  final int count;

  Duration get rest => window - work;
}

/// Prescribed EMOM loads for Gold.
final class GoldEmomLoads {
  const GoldEmomLoads({
    required this.plateKg,
    required this.dumbbellKg,
    required this.kettlebellKg,
    required this.barbellKg,
  });

  final int plateKg;
  final int dumbbellKg;
  final int kettlebellKg;
  final int barbellKg;
}
