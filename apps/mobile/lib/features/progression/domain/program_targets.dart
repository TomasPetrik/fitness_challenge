import 'dart:math' as math;

import 'package:fitness_challenge/features/progression/domain/strength_work.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';

/// Smallest result that still follows the plan, and a very good one.
typedef ProgressTarget = ({double low, double high});

/// The target of one week, on the day the plan trains it.
typedef ProgressBandPoint = ({DateTime at, ProgressTarget target});

/// What the running program expects from the strength and EMOM trainings.
final class ProgramTargets {
  ProgramTargets(this.calendar);

  final ProgramCalendar calendar;

  /// Fewest and most repetitions in a set of the program.
  static const int minimumSetRepetitions = 3;
  static const int maximumSetRepetitions = 5;

  /// An athlete this many weeks behind the EMOM plan is at its lower edge.
  static const int emomWeeksBehind = 2;

  final Map<int, ProgramSchedule> _schedules = <int, ProgramSchedule>{};
  final Map<String, Map<int, double>> _emom = <String, Map<int, double>>{};

  double get bodyWeightKg => calendar.inputs.bodyWeightKg;

  /// Weeks trained before the end was changed keep the numbers they had.
  ProgramSchedule _scheduleOf(int week) {
    final int key = calendar.pastEnds.isEmpty ? 1 : week;
    return _schedules[key] ??= calendar.scheduleOf(key);
  }

  /// Null outside of the program.
  int? weekOf(DateTime at) {
    final DateTime day = at.toLocal();
    final int week = calendar.weekAt(day);
    return week < 1 || calendar.isOver(day) ? null : week;
  }

  /// Planned load of the week lifted three times in every set, and five times.
  ///
  /// Three is the least that lets the load grow (chapter 7.1.3). Both edges
  /// are maximums estimated with the table of chapter 2.2.1 A.
  ProgressTarget? strengthTarget(String move, int week) {
    final StrengthLift? lift = strengthLiftOf(move);
    final double? load = lift == null
        ? null
        : _scheduleOf(week).strengthWeekOf(week).loadsKg[lift];
    if (load == null) {
      return null;
    }
    final double body = lift!.addsBodyWeight ? bodyWeightKg : 0;
    return (
      low: estimatedMax(load, minimumSetRepetitions, addedBodyWeightKg: body),
      high: estimatedMax(load, maximumSetRepetitions, addedBodyWeightKg: body),
    );
  }

  /// Maximum from the test the program was calculated from.
  double? testedMax(String move) {
    final StrengthLift? lift = strengthLiftOf(move);
    if (lift == null) {
      return null;
    }
    final LiftResult result = calendar.inputs.lift(lift);
    if (result.loadKg <= 0) {
      return null;
    }
    return calendar.inputs.maxEntryMode == MaxEntryMode.oneRepMax
        ? result.loadKg
        : estimatedMax(
            result.loadKg,
            result.repetitions,
            addedBodyWeightKg: lift.addsBodyWeight ? bodyWeightKg : 0,
          );
  }

  List<ProgressBandPoint> strengthBand(String move) {
    return <ProgressBandPoint>[
      for (var week = 1; week <= calendar.weekCount; week++)
        if (_dayOf(week, (ProgramPart part) => _trains(part, week, move))
            case final DateTime at)
          if (strengthTarget(move, week) case final ProgressTarget target)
            (at: at, target: target),
    ];
  }

  /// Planned repetitions of the week, and the plan two weeks before.
  ProgressTarget? emomTarget(String move, int week) {
    final Map<int, double> planned = _emomPlan(move);
    final double? high = planned[math.min(week, _lastWeek)];
    if (high == null) {
      return null;
    }
    final double behind = _emomAt(planned, week - emomWeeksBehind);
    return (low: math.max(1, math.min(high, behind)), high: high);
  }

  List<ProgressBandPoint> emomBand(String move) {
    return <ProgressBandPoint>[
      for (var week = 1; week <= calendar.weekCount; week++)
        if (_dayOf(week, (ProgramPart part) => part == ProgramPart.emom)
            case final DateTime at)
          if (emomTarget(move, week) case final ProgressTarget target)
            (at: at, target: target),
    ];
  }

  /// The second EMOM of a week has half of the minutes, so its total cannot be
  /// compared with the first one.
  bool isShortEmom(DateTime at, int minutes) {
    final int? week = weekOf(at);
    final int? planned = week == null
        ? null
        : _scheduleOf(week).complexWeekOf(week)?.emom.blockMinutes;
    return planned != null && minutes > 0 && minutes <= (planned + 1) ~/ 2;
  }

  int get _lastWeek => calendar.period.weekCount;

  /// Planned repetitions by week. An exercise is not in every week.
  Map<int, double> _emomPlan(String move) {
    return _emom[move] ??= <int, double>{
      for (var week = 1; week <= _lastWeek; week++)
        if (_scheduleOf(week).complexWeekOf(week) case final ComplexWeek plan)
          for (final EmomTarget target in plan.emom.targets)
            if (target.repetitions case final int repetitions
                when target.exercise.moveFor(calendar.inputs.level).name ==
                    move)
              week: (repetitions * plan.emom.blockMinutes).toDouble(),
    };
  }

  /// The plan on the line between its weeks. Before the first one it goes on
  /// with the same slope.
  double _emomAt(Map<int, double> planned, int week) {
    final List<int> weeks = planned.keys.toList()..sort();
    if (weeks.length == 1) {
      return planned[weeks.single]!;
    }
    var after = 1;
    while (after < weeks.length - 1 && weeks[after] < week) {
      after++;
    }
    final int from = weeks[after - 1];
    final int to = weeks[after];
    final double share = (week - from) / (to - from);
    return planned[from]! + (planned[to]! - planned[from]!) * share;
  }

  DateTime? _dayOf(int week, bool Function(ProgramPart part) test) {
    for (var position = 0; position < calendar.daysIn(week); position++) {
      if (calendar.partsOf(week, position).any(test)) {
        return calendar.dateOf(week, position);
      }
    }
    return null;
  }

  bool _trains(ProgramPart part, int week, String move) {
    if (!part.isStrength) {
      return false;
    }
    final bool squat = usesSquat(part, week);
    if (move == StandardMove.strengthSquat.name) {
      return squat;
    }
    return move != StandardMove.strengthDeadlift.name || !squat;
  }
}

/// The lift of the program behind a stored move name.
StrengthLift? strengthLiftOf(String move) {
  for (final StrengthLift lift in StrengthLift.values) {
    if (strengthMoveOf(lift).name == move) {
      return lift;
    }
  }
  return null;
}
