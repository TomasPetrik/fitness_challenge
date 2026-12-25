import 'dart:math' as math;

import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_competition.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';

/// One training inside a day of the plan.
enum ProgramPart {
  strengthA,
  strengthB,
  strengthC,
  strength,
  halfStrength,
  emom,
  halfEmom,

  speedFit,
  sprint,
  tempo,
  longTempo,
  simulation,
  easySimulation,

  /// The whole test of the standard at 90 %, two days before a competition.
  competitionTest,

  /// Mobility and 30 minutes of zone 2 the day before a competition. The app
  /// only names the mobility.
  mobilityCardio,
  lightCardio;

  /// Each attempt is a training of its own.
  static const int speedFitAttempts = 3;

  /// Trainings needed before this part is done.
  int get attempts => this == speedFit ? speedFitAttempts : 1;

  bool get isStrength => switch (this) {
    strengthA || strengthB || strengthC || strength || halfStrength => true,
    _ => false,
  };

  bool get isEmom => this == emom || this == halfEmom;

  /// Null for a part that is not cardio.
  CardioMode? get cardioMode => switch (this) {
    sprint => CardioMode.sprint,
    tempo || longTempo => CardioMode.steady,
    lightCardio || mobilityCardio => CardioMode.zone2,
    _ => null,
  };

  /// The training screen that runs this part.
  TrainingKind kindFor(StandardLevel level) => switch (this) {
    strengthA ||
    strengthB ||
    strengthC ||
    strength ||
    halfStrength => TrainingKind.strength,
    emom || halfEmom => TrainingKind.emom,
    speedFit => TrainingKind.speedFit,
    sprint ||
    tempo ||
    longTempo ||
    mobilityCardio ||
    lightCardio => TrainingKind.cardio,
    simulation || easySimulation || competitionTest => level.kind,
  };
}

/// Part of the preparation with its own seven days that repeat every week.
/// The days are chapter 3.5 of the PROFESIONÁL plan.
enum ProgramPhase {
  strength(<List<ProgramPart>>[
    <ProgramPart>[ProgramPart.strengthA],
    <ProgramPart>[ProgramPart.lightCardio],
    <ProgramPart>[ProgramPart.strengthB],
    <ProgramPart>[ProgramPart.lightCardio],
    <ProgramPart>[ProgramPart.strengthC],
    <ProgramPart>[ProgramPart.lightCardio],
    <ProgramPart>[],
  ]),
  complex(<List<ProgramPart>>[
    <ProgramPart>[
      ProgramPart.strength,
      ProgramPart.speedFit,
      ProgramPart.sprint,
    ],
    <ProgramPart>[ProgramPart.lightCardio],
    <ProgramPart>[ProgramPart.emom, ProgramPart.tempo],
    <ProgramPart>[ProgramPart.lightCardio],
    <ProgramPart>[ProgramPart.simulation],
    <ProgramPart>[ProgramPart.halfStrength, ProgramPart.halfEmom],
    <ProgramPart>[],
  ]),
  finalMonth(<List<ProgramPart>>[
    <ProgramPart>[
      ProgramPart.strength,
      ProgramPart.speedFit,
      ProgramPart.sprint,
    ],
    <ProgramPart>[ProgramPart.emom, ProgramPart.tempo],
    <ProgramPart>[ProgramPart.lightCardio],
    <ProgramPart>[ProgramPart.simulation],
    <ProgramPart>[ProgramPart.easySimulation],
    <ProgramPart>[ProgramPart.halfStrength, ProgramPart.halfEmom],
    <ProgramPart>[ProgramPart.longTempo],
  ]);

  const ProgramPhase(this.days);

  final List<List<ProgramPart>> days;

  /// Only light cardio can be given up for a day off.
  bool canRest(int day) {
    return days[day].length == 1 && days[day].single == ProgramPart.lightCardio;
  }

  bool isDemanding(int day) => days[day].isNotEmpty && !canRest(day);
}

/// Which day of the plan falls on which day of the week.
final class ProgramWeekLayout {
  const ProgramWeekLayout({
    this.order = _standardOrder,
    this.restDays = const <int>{},
  });

  static const int length = 7;
  static const List<int> _standardOrder = <int>[0, 1, 2, 3, 4, 5, 6];

  /// Day of the plan (0–6) at each position. Position 0 is the weekday the
  /// plan started on.
  final List<int> order;

  /// Days of the plan with light cardio changed to a day off.
  final Set<int> restDays;

  /// The placement the plan comes with.
  bool get isStandard =>
      restDays.isEmpty &&
      _standardOrder.every((int position) => order[position] == position);

  List<ProgramPart> partsAt(ProgramPhase phase, int position) {
    final int day = order[position];
    return restDays.contains(day) ? const <ProgramPart>[] : phase.days[day];
  }

  /// Every training [days] weekdays later, or earlier when negative.
  ProgramWeekLayout rotated([int days = 1]) => _withOrder(<int>[
    for (var position = 0; position < length; position++)
      order[(position - days) % length],
  ]);

  ProgramWeekLayout swapped(int from, int to) {
    final List<int> next = order.toList();
    next[from] = order[to];
    next[to] = order[from];
    return _withOrder(next);
  }

  ProgramWeekLayout withRestToggled(ProgramPhase phase, int position) {
    final int day = order[position];
    if (!phase.canRest(day)) {
      return this;
    }
    return ProgramWeekLayout(
      order: order,
      restDays: restDays.contains(day)
          ? restDays.difference(<int>{day})
          : <int>{...restDays, day},
    );
  }

  /// More demanding days follow each other than the plan intends. The week
  /// repeats, so its last day touches the first one.
  bool hasLessRecovery(ProgramPhase phase) {
    return _demandingPairs(phase, order) >
        _demandingPairs(phase, _standardOrder);
  }

  static int _demandingPairs(ProgramPhase phase, List<int> order) {
    var pairs = 0;
    for (var position = 0; position < length; position++) {
      if (phase.isDemanding(order[position]) &&
          phase.isDemanding(order[(position + 1) % length])) {
        pairs++;
      }
    }
    return pairs;
  }

  ProgramWeekLayout _withOrder(List<int> next) {
    return ProgramWeekLayout(order: next, restDays: restDays);
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'order': order,
      if (restDays.isNotEmpty) 'rest': restDays.toList()..sort(),
    };
  }

  static ProgramWeekLayout? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final List<int>? order = _order(raw['order']);
    final Object? rest = raw['rest'];
    return order == null
        ? null
        : ProgramWeekLayout(
            order: order,
            restDays: <int>{
              if (rest is List)
                for (final Object? day in rest)
                  if (day is int && day >= 0 && day < length) day,
            },
          );
  }

  static List<int>? _order(Object? raw) {
    if (raw is! List) {
      return null;
    }
    final List<int> days = raw.whereType<int>().toList();
    final bool isComplete =
        raw.length == length &&
        days.toSet().containsAll(_standardOrder) &&
        days.length == length;
    return isComplete ? days : null;
  }
}

/// A day of the plan whose setups were written into the trainings.
typedef ProgramDayKey = ({int week, int day});

/// Last day of the plan and whether it is a competition.
typedef ProgramEnd = ({DateTime date, bool isCompetition});

/// The plan the athlete is following: when it started and how the days of
/// each week are placed. Trainings done are never stored here, they are read
/// from the history.
final class ProgramCalendar {
  ProgramCalendar({
    required this.productId,
    required this.startDate,
    required this.inputs,
    this.layouts = const <int, ProgramWeekLayout>{},
    this.moves = const <int, List<int>>{},
    this.pastEnds = const <int, ProgramEnd>{},
    this.applied,
    this.isEnded = false,
  });

  /// Training plan the calendar was made from.
  final String productId;

  /// Local date without time. The first day of week 1.
  final DateTime startDate;

  /// Calculator inputs at the time the plan was set. Later edits of the form
  /// do not change a running plan.
  final ProgramInputs inputs;

  /// Confirmed placement of days, by the first week it is used in. It lasts
  /// until the next one or until the phase ends.
  final Map<int, ProgramWeekLayout> layouts;

  /// Order of days in a single week after trainings were moved.
  final Map<int, List<int>> moves;

  /// Ends the plan had before they were changed, by the last week each one
  /// was used in. Weeks already trained keep their phase and numbers.
  final Map<int, ProgramEnd> pastEnds;

  final ProgramDayKey? applied;

  /// Kept instead of deleted, so another phone does not bring the plan back.
  final bool isEnded;

  late final ProgramPeriod period = inputs.periodFrom(startDate);

  /// Weeks in the calendar. The last one can be short.
  int get weekCount => period.calendarWeekCount;

  /// The last day of the plan.
  DateTime get endDate => period.end;

  /// Days of [week] that belong to the plan.
  int daysIn(int week) {
    return math.min(
      ProgramWeekLayout.length,
      period.dayCount - (week - 1) * ProgramWeekLayout.length,
    );
  }

  bool isOver(DateTime date) => daysBetween(endDate, date) > 0;

  late final List<ProgramPhase> _phases = <ProgramPhase>[
    for (var week = 1; week <= weekCount; week++) _phaseIn(week),
  ];

  ProgramPhase phaseOf(int week) => _phases[week.clamp(1, weekCount) - 1];

  ProgramPhase _phaseIn(int week) {
    final ProgramPeriod period = _inputsOf(week).periodFrom(startDate);
    if (week <= period.strengthWeekCount) {
      return ProgramPhase.strength;
    }
    return week > period.weekCount - ProgramSchedule.weeksPerMonth
        ? ProgramPhase.finalMonth
        : ProgramPhase.complex;
  }

  /// First of the weeks in a row that share the phase of [week].
  int phaseStartOf(int week) {
    var first = week;
    while (first > 1 && phaseOf(first - 1) == phaseOf(week)) {
      first--;
    }
    return first;
  }

  /// Inputs with the end that [week] was planned for.
  ProgramInputs _inputsOf(int week) {
    int? lastWeek;
    for (final int key in pastEnds.keys) {
      if (key >= week && (lastWeek == null || key < lastWeek)) {
        lastWeek = key;
      }
    }
    final ProgramEnd? end = pastEnds[lastWeek];
    return end == null
        ? inputs
        : inputs.withEnd(
            end.date,
            from: startDate,
            isCompetition: end.isCompetition,
          );
  }

  /// Numbers for the trainings of [week].
  ProgramSchedule scheduleOf(int week) =>
      calculateProgram(_inputsOf(week), start: startDate);

  /// Null in a plan without a competition. Zero on its day.
  int? daysToCompetition(int week, int position) {
    final ProgramInputs inputs = _inputsOf(week);
    return inputs.endsWithCompetition
        ? daysBetween(dateOf(week, position), inputs.periodFrom(startDate).end)
        : null;
  }

  /// Below 1 before the plan starts and above [weekCount] after it ends.
  int weekAt(DateTime date) => (daysBetween(startDate, date) / 7).floor() + 1;

  int positionAt(DateTime date) => daysBetween(startDate, date) % 7;

  DateTime dateOf(int week, int position) =>
      addDays(startDate, (week - 1) * ProgramWeekLayout.length + position);

  /// Null until the athlete confirms the training days of the phase.
  ProgramWeekLayout? confirmedLayoutOf(int week) {
    for (var from = week; from >= phaseStartOf(week); from--) {
      if (layouts[from] case final ProgramWeekLayout layout) {
        return layout;
      }
    }
    return null;
  }

  /// Days of [week] with the moves made in it.
  ProgramWeekLayout layoutOf(int week) {
    final ProgramWeekLayout base =
        confirmedLayoutOf(week) ?? const ProgramWeekLayout();
    final List<int>? moved = moves[week];
    return moved == null
        ? base
        : ProgramWeekLayout(order: moved, restDays: base.restDays);
  }

  List<ProgramPart> partsOf(int week, int position) {
    final List<ProgramPart> parts = layoutOf(
      week,
    ).partsAt(phaseOf(week), position);
    final int? daysLeft = daysToCompetition(week, position);
    return daysLeft == null ? parts : partsBeforeCompetition(parts, daysLeft);
  }

  /// [layout] from [week] on. Moves made from that week are dropped.
  ProgramCalendar withLayout(int week, ProgramWeekLayout layout) {
    return _copyWith(
      layouts: <int, ProgramWeekLayout>{
        for (final MapEntry<int, ProgramWeekLayout> entry in layouts.entries)
          if (entry.key < week || phaseOf(entry.key) != phaseOf(week))
            entry.key: entry.value,
        week: layout,
      },
      moves: _before(moves, week),
    );
  }

  /// Another last day. The trainings from [fromWeek] on are calculated for
  /// it, the weeks before stay as they were. Days placed for the changed
  /// weeks are dropped.
  ProgramCalendar withEnd(
    DateTime date, {
    required bool isCompetition,
    required int fromWeek,
  }) {
    final ProgramDayKey? applied = this.applied;
    return ProgramCalendar(
      productId: productId,
      startDate: startDate,
      inputs: inputs.withEnd(
        date,
        from: startDate,
        isCompetition: isCompetition,
      ),
      layouts: _before(layouts, fromWeek),
      moves: _before(moves, fromWeek),
      pastEnds: <int, ProgramEnd>{
        if (fromWeek > 1)
          fromWeek - 1: (
            date: endDate,
            isCompetition: inputs.endsWithCompetition,
          ),
        // An end that was already replaced in the same week stays.
        ..._before(pastEnds, fromWeek),
      },
      // The setups of today were written with the numbers of the old end.
      applied: applied != null && applied.week >= fromWeek ? null : applied,
      isEnded: isEnded,
    );
  }

  static Map<int, T> _before<T>(Map<int, T> byWeek, int week) => <int, T>{
    for (final MapEntry<int, T> entry in byWeek.entries)
      if (entry.key < week) entry.key: entry.value,
  };

  /// Takes over the days and the end chosen in [other], which was opened for
  /// [week]. Everything else in this plan stays.
  ProgramCalendar withChoiceOf(ProgramCalendar other, int week) {
    final ProgramCalendar moved = withStart(other.startDate);
    final bool sameEnd =
        moved.endDate == other.endDate &&
        moved.inputs.endsWithCompetition == other.inputs.endsWithCompetition;
    final ProgramCalendar next = sameEnd
        ? moved
        : moved.withEnd(
            other.endDate,
            isCompetition: other.inputs.endsWithCompetition,
            fromWeek: week,
          );
    return next.withLayout(week, other.layoutOf(week));
  }

  /// The same plan from another day. Only for a plan that has not started.
  ProgramCalendar withStart(DateTime date) {
    return _copyWith(
      startDate: addDays(date, 0),
      inputs: inputs.withStart(date, from: startDate),
    );
  }

  /// Two days of [week] change places. Other weeks stay.
  ProgramCalendar withMove(int week, int from, int to) {
    return _copyWith(
      moves: <int, List<int>>{
        ...moves,
        week: layoutOf(week).swapped(from, to).order,
      },
    );
  }

  ProgramCalendar withApplied(ProgramDayKey day) => _copyWith(applied: day);

  ProgramCalendar ended() => _copyWith(isEnded: true);

  ProgramCalendar _copyWith({
    DateTime? startDate,
    ProgramInputs? inputs,
    Map<int, ProgramWeekLayout>? layouts,
    Map<int, List<int>>? moves,
    ProgramDayKey? applied,
    bool? isEnded,
  }) {
    return ProgramCalendar(
      productId: productId,
      startDate: startDate ?? this.startDate,
      inputs: inputs ?? this.inputs,
      layouts: layouts ?? this.layouts,
      moves: moves ?? this.moves,
      pastEnds: pastEnds,
      applied: applied ?? this.applied,
      isEnded: isEnded ?? this.isEnded,
    );
  }

  Map<String, Object?> toJson() {
    final ProgramDayKey? applied = this.applied;
    return <String, Object?>{
      'productId': productId,
      'startDate': dateToText(startDate),
      'inputs': inputs.toJson(),
      'layouts': <String, Object?>{
        for (final MapEntry<int, ProgramWeekLayout> entry in layouts.entries)
          '${entry.key}': entry.value.toJson(),
      },
      'moves': <String, Object?>{
        for (final MapEntry<int, List<int>> entry in moves.entries)
          '${entry.key}': entry.value,
      },
      'pastEnds': <String, Object?>{
        for (final MapEntry<int, ProgramEnd> entry in pastEnds.entries)
          '${entry.key}': <String, Object?>{
            'date': dateToText(entry.value.date),
            'competition': entry.value.isCompetition,
          },
      },
      if (applied != null)
        'applied': <String, Object?>{'week': applied.week, 'day': applied.day},
      'ended': isEnded,
    };
  }

  /// Null when the plan cannot be placed in the calendar.
  static ProgramCalendar? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final Object? productId = raw['productId'];
    final DateTime? startDate = dateFromText(raw['startDate']);
    final ProgramInputs? inputs = ProgramInputs.tryParse(raw['inputs']);
    if (productId is! String || startDate == null || inputs == null) {
      return null;
    }
    final Object? applied = raw['applied'];
    return ProgramCalendar(
      productId: productId,
      startDate: startDate,
      inputs: inputs,
      layouts: _byWeek(raw['layouts'], ProgramWeekLayout.tryParse),
      moves: _byWeek(raw['moves'], ProgramWeekLayout._order),
      pastEnds: _byWeek(raw['pastEnds'], _pastEnd),
      applied: applied is Map
          ? switch ((applied['week'], applied['day'])) {
              (final int week, final int day) => (week: week, day: day),
              _ => null,
            }
          : null,
      isEnded: raw['ended'] == true,
    );
  }

  static ProgramEnd? _pastEnd(Object? raw) {
    final DateTime? date = raw is Map ? dateFromText(raw['date']) : null;
    return date == null
        ? null
        : (date: date, isCompetition: (raw! as Map)['competition'] == true);
  }

  static Map<int, T> _byWeek<T>(Object? raw, T? Function(Object?) parse) {
    final Map<int, T> weeks = <int, T>{};
    if (raw is Map) {
      for (final MapEntry<Object?, Object?> entry in raw.entries) {
        final int? week = int.tryParse('${entry.key}');
        final T? value = parse(entry.value);
        if (week != null && week >= 1 && value != null) {
          weeks[week] = value;
        }
      }
    }
    return weeks;
  }
}
