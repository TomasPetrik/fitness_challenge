import 'dart:math' as math;

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';

/// How long the athlete prepares. Four months and more add a strength phase.
enum PreparationLength { oneMonth, twoMonths, threeMonths, fourMonthsOrMore }

/// How the entered strength numbers are meant.
enum MaxEntryMode { oneRepMax, repetitionTest }

/// Lifts of the strength training. Squat is used only with a strength phase.
enum StrengthLift {
  pullUp(plateStepKg: 1.25, weeklyStepKg: 1.25, addsBodyWeight: true),
  dip(plateStepKg: 1.25, weeklyStepKg: 2.5, addsBodyWeight: true),
  deadlift(plateStepKg: 2.5, weeklyStepKg: 2.5, addsBodyWeight: false),
  squat(plateStepKg: 2.5, weeklyStepKg: 2.5, addsBodyWeight: false);

  const StrengthLift({
    required this.plateStepKg,
    required this.weeklyStepKg,
    required this.addsBodyWeight,
  });

  final double plateStepKg;
  final double weeklyStepKg;

  /// The entered load is extra weight on top of the body.
  final bool addsBodyWeight;
}

/// The six stops of a standard, in competition order. The position matches
/// `StandardLevel.moves`.
enum ProgramExercise {
  pullUp(testDivisor: 3, exampleTestResult: 9),
  squat(testDivisor: 3, exampleTestResult: 30),
  dip(testDivisor: 3, exampleTestResult: 15),
  lunge(testDivisor: 3, exampleTestResult: 24),
  legRaise(testDivisor: 4, exampleTestResult: 20),
  burpee(testDivisor: 4, exampleTestResult: 16, maximumEmom: 5);

  const ProgramExercise({
    required this.testDivisor,
    required this.exampleTestResult,
    this.maximumEmom,
  });

  static const int maximumTestResult = 99;

  /// Table 2.2.2 B of the plan: test result ÷ this = first EMOM week.
  final int testDivisor;

  /// Example result from the same chapter.
  final int exampleTestResult;

  /// Most repetitions a minute the plan ever asks for.
  final int? maximumEmom;

  int capEmom(int repetitions) {
    return math.min(repetitions, maximumEmom ?? repetitions);
  }

  bool get isLegExercise => this == squat || this == lunge;

  StandardMove moveFor(StandardLevel level) => level.moves[index];
}

/// Result of one lift: the load, and the repetitions when it was a test.
final class LiftResult {
  const LiftResult({
    required this.loadKg,
    this.repetitions = defaultRepetitions,
  });

  static const int defaultRepetitions = 5;
  static const int maximumRepetitions = 10;

  final double loadKg;
  final int repetitions;

  LiftResult copyWith({double? loadKg, int? repetitions}) {
    return LiftResult(
      loadKg: loadKg ?? this.loadKg,
      repetitions: repetitions ?? this.repetitions,
    );
  }

  LiftResult normalized() {
    return LiftResult(
      loadKg: loadKg.isFinite && loadKg > 0 ? loadKg : 0,
      repetitions: repetitions.clamp(1, maximumRepetitions),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiftResult &&
        other.loadKg == loadKg &&
        other.repetitions == repetitions;
  }

  @override
  int get hashCode => Object.hash(loadKg, repetitions);
}

/// Everything the calculator asks for. Defaults are the example from the plan.
final class ProgramInputs {
  const ProgramInputs({
    this.length = PreparationLength.twoMonths,
    this.longPreparationMonths = minimumLongMonths,
    this.startDate,
    this.endDate,
    this.endsWithCompetition = true,
    this.level = StandardLevel.gold,
    this.sex = Sex.male,
    this.bodyWeightKg = defaultBodyWeightKg,
    this.maxEntryMode = MaxEntryMode.oneRepMax,
    this.lifts = defaultLifts,
    this.enduranceTests = const <ProgramExercise, int>{},
    this.verifiedStarts = const <ProgramExercise, int>{},
  });

  /// Sex, weight, and the hardest standard come from the profile.
  factory ProgramInputs.fromProfile(AthleteProfile profile) {
    final TrainingStandard? hardest = orderedStandards(
      profile.standards,
    ).lastOrNull;
    return ProgramInputs(
      level: switch (hardest) {
        TrainingStandard.bronze => StandardLevel.bronze,
        TrainingStandard.silver => StandardLevel.silver,
        TrainingStandard.gold || null => StandardLevel.gold,
      },
      sex: profile.sex,
      bodyWeightKg: profile.weightKg?.toDouble() ?? defaultBodyWeightKg,
    ).normalized();
  }

  static const int minimumLongMonths = 4;
  static const int maximumLongMonths = 12;
  static const double minimumBodyWeightKg = 30;
  static const double defaultBodyWeightKg = 80;

  static const Map<StrengthLift, LiftResult> defaultLifts =
      <StrengthLift, LiftResult>{
        StrengthLift.pullUp: LiftResult(loadKg: 40),
        StrengthLift.dip: LiftResult(loadKg: 80),
        StrengthLift.deadlift: LiftResult(loadKg: 180),
        StrengthLift.squat: LiftResult(loadKg: 160),
      };

  final PreparationLength length;

  /// Used only with [PreparationLength.fourMonthsOrMore].
  final int longPreparationMonths;

  /// First day of the preparation when it was chosen by date. A running plan
  /// has its own start.
  final DateTime? startDate;

  /// Last day of the preparation when it was chosen by date. It then decides
  /// the length instead of the months.
  final DateTime? endDate;

  /// The last day is a competition, so the days before it are lighter.
  final bool endsWithCompetition;
  final StandardLevel level;
  final Sex sex;
  final double bodyWeightKg;
  final MaxEntryMode maxEntryMode;
  final Map<StrengthLift, LiftResult> lifts;

  /// Most repetitions in the endurance test. A missing exercise uses the
  /// example result.
  final Map<ProgramExercise, int> enduranceTests;

  /// Repetitions a minute held in the five-minute check EMOM. Optional.
  final Map<ProgramExercise, int> verifiedStarts;

  int get totalMonths => switch (length) {
    PreparationLength.oneMonth => 1,
    PreparationLength.twoMonths => 2,
    PreparationLength.threeMonths => 3,
    PreparationLength.fourMonthsOrMore => longPreparationMonths,
  };

  /// Day a plan set [today] would begin. A chosen day that has passed is not
  /// used.
  DateTime startFrom(DateTime today) {
    final DateTime? start = startDate;
    final DateTime date = addDays(today, 0);
    return start == null || start.isBefore(date) ? date : start;
  }

  /// The preparation when it begins on [start]. An end date that leaves too
  /// little or too much time for the plan is not used.
  ProgramPeriod periodFrom(DateTime start) {
    final DateTime? end = endDate;
    return end != null && ProgramPeriod.allows(start, end)
        ? ProgramPeriod.until(start, end)
        : ProgramPeriod.weeks(
            start,
            totalMonths * ProgramSchedule.weeksPerMonth,
          );
  }

  LiftResult lift(StrengthLift lift) {
    return lifts[lift] ?? const LiftResult(loadKg: 0);
  }

  int testResult(ProgramExercise exercise) {
    return enduranceTests[exercise] ?? exercise.exampleTestResult;
  }

  /// Repetitions a minute from the test alone: divided and rounded down.
  int calculatedStart(ProgramExercise exercise) {
    return exercise.capEmom(
      math.max(1, testResult(exercise) ~/ exercise.testDivisor),
    );
  }

  /// Repetitions a minute in the first EMOM week: the calculated count, or the
  /// verified one when it is lower.
  int startRepetitions(ProgramExercise exercise) {
    final int calculated = calculatedStart(exercise);
    return math.min(calculated, verifiedStarts[exercise] ?? calculated);
  }

  /// The verified count replaces the calculated one.
  bool isStartLowered(ProgramExercise exercise) {
    return startRepetitions(exercise) < calculatedStart(exercise);
  }

  /// The length in months replaces a chosen last day. The first day stays.
  ProgramInputs withMonths(int months) {
    return _copyWith(
      length: PreparationLength
          .values[math.min(months, PreparationLength.values.length) - 1],
      longPreparationMonths: months < minimumLongMonths
          ? longPreparationMonths
          : months,
      startDate: startDate,
      endDate: null,
    );
  }

  /// Another first day for a preparation that begins on [from]. A length in
  /// months stays, and so does a chosen last day.
  ProgramInputs withStart(DateTime date, {required DateTime from}) {
    if (daysBetween(from, date) == 0) {
      return this;
    }
    final ProgramInputs moved = _copyWith(
      length: length,
      longPreparationMonths: longPreparationMonths,
      startDate: date,
      endDate: endDate,
    );
    final DateTime? end = endDate;
    return end == null ? moved : moved.withEnd(end, from: date);
  }

  /// Another last day for a preparation that begins on [from]. When the days
  /// make whole months, it is the same as choosing the months.
  ProgramInputs withEnd(
    DateTime date, {
    required DateTime from,
    bool? isCompetition,
  }) {
    final int? months = ProgramPeriod.allows(from, date)
        ? ProgramPeriod.until(from, date).wholeMonths
        : null;
    final ProgramInputs base = months == null ? this : withMonths(months);
    return base._copyWith(
      length: base.length,
      longPreparationMonths: base.longPreparationMonths,
      startDate: startDate,
      endDate: months == null ? date : null,
      endsWithCompetition: isCompetition,
    );
  }

  /// The dates and the length the form comes with. The rest stays.
  ProgramInputs withDefaultPeriod() {
    const ProgramInputs defaults = ProgramInputs();
    return _copyWith(
      length: defaults.length,
      longPreparationMonths: defaults.longPreparationMonths,
      startDate: null,
      endDate: null,
    );
  }

  /// The form still has the dates it comes with [today].
  bool hasDefaultPeriod(DateTime today) =>
      endDate == null &&
      length == const ProgramInputs().length &&
      daysBetween(today, startFrom(today)) == 0;

  ProgramInputs copyWith({
    bool? endsWithCompetition,
    StandardLevel? level,
    Sex? sex,
    double? bodyWeightKg,
    MaxEntryMode? maxEntryMode,
    Map<StrengthLift, LiftResult>? lifts,
    Map<ProgramExercise, int>? enduranceTests,
    Map<ProgramExercise, int>? verifiedStarts,
  }) {
    return _copyWith(
      length: length,
      longPreparationMonths: longPreparationMonths,
      startDate: startDate,
      endDate: endDate,
      endsWithCompetition: endsWithCompetition,
      level: level,
      sex: sex,
      bodyWeightKg: bodyWeightKg,
      maxEntryMode: maxEntryMode,
      lifts: lifts,
      enduranceTests: enduranceTests,
      verifiedStarts: verifiedStarts,
    );
  }

  ProgramInputs _copyWith({
    required PreparationLength length,
    required int longPreparationMonths,
    required DateTime? startDate,
    required DateTime? endDate,
    bool? endsWithCompetition,
    StandardLevel? level,
    Sex? sex,
    double? bodyWeightKg,
    MaxEntryMode? maxEntryMode,
    Map<StrengthLift, LiftResult>? lifts,
    Map<ProgramExercise, int>? enduranceTests,
    Map<ProgramExercise, int>? verifiedStarts,
  }) {
    return ProgramInputs(
      length: length,
      longPreparationMonths: longPreparationMonths,
      startDate: startDate,
      endDate: endDate,
      endsWithCompetition: endsWithCompetition ?? this.endsWithCompetition,
      level: level ?? this.level,
      sex: sex ?? this.sex,
      bodyWeightKg: bodyWeightKg ?? this.bodyWeightKg,
      maxEntryMode: maxEntryMode ?? this.maxEntryMode,
      lifts: lifts ?? this.lifts,
      enduranceTests: enduranceTests ?? this.enduranceTests,
      verifiedStarts: verifiedStarts ?? this.verifiedStarts,
    );
  }

  ProgramInputs withLift(StrengthLift lift, LiftResult result) {
    return copyWith(lifts: <StrengthLift, LiftResult>{...lifts, lift: result});
  }

  ProgramInputs withTestResult(ProgramExercise exercise, int repetitions) {
    return copyWith(
      enduranceTests: <ProgramExercise, int>{
        ...enduranceTests,
        exercise: repetitions,
      },
    );
  }

  /// Null, or a count that would not lower the start, returns to the
  /// calculated one.
  ProgramInputs withVerifiedStart(ProgramExercise exercise, int? repetitions) {
    final bool lowers =
        repetitions != null && repetitions < calculatedStart(exercise);
    return copyWith(
      verifiedStarts: <ProgramExercise, int>{
        ...verifiedStarts,
        exercise: lowers ? repetitions : 0,
      },
    ).normalized();
  }

  /// Every value inside the limits of the form.
  ProgramInputs normalized() {
    return ProgramInputs(
      length: length,
      longPreparationMonths: longPreparationMonths.clamp(
        minimumLongMonths,
        maximumLongMonths,
      ),
      startDate: startDate,
      endDate: endDate,
      endsWithCompetition: endsWithCompetition,
      level: level,
      sex: sex,
      bodyWeightKg: _bodyWeight(bodyWeightKg),
      maxEntryMode: maxEntryMode,
      lifts: <StrengthLift, LiftResult>{
        for (final StrengthLift item in StrengthLift.values)
          item: lift(item).normalized(),
      },
      enduranceTests: <ProgramExercise, int>{
        for (final ProgramExercise exercise in ProgramExercise.values)
          exercise: testResult(
            exercise,
          ).clamp(1, ProgramExercise.maximumTestResult),
      },
      verifiedStarts: <ProgramExercise, int>{
        for (final MapEntry<ProgramExercise, int> entry
            in verifiedStarts.entries)
          if (entry.value >= 1)
            entry.key: math.min(entry.value, ProgramExercise.maximumTestResult),
      },
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'length': length.name,
      'longPreparationMonths': longPreparationMonths,
      if (startDate case final DateTime start) 'startDate': dateToText(start),
      if (endDate case final DateTime end) 'endDate': dateToText(end),
      'endsWithCompetition': endsWithCompetition,
      'level': level.name,
      'sex': sex.name,
      'bodyWeightKg': bodyWeightKg,
      'maxEntryMode': maxEntryMode.name,
      'lifts': <String, Object?>{
        for (final StrengthLift item in StrengthLift.values)
          item.name: <String, Object?>{
            'loadKg': lift(item).loadKg,
            'repetitions': lift(item).repetitions,
          },
      },
      'enduranceTests': <String, Object?>{
        for (final ProgramExercise exercise in ProgramExercise.values)
          exercise.name: testResult(exercise),
      },
      'verifiedStarts': <String, Object?>{
        for (final MapEntry<ProgramExercise, int> entry
            in verifiedStarts.entries)
          entry.key.name: entry.value,
      },
    };
  }

  /// Null when [raw] is not a saved form. A single bad value falls back to
  /// its default, so the rest of the form survives.
  static ProgramInputs? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    const ProgramInputs defaults = ProgramInputs();
    final Object? lifts = raw['lifts'];
    final Object? tests = raw['enduranceTests'];
    final Object? verified = raw['verifiedStarts'];
    return ProgramInputs(
      length:
          _named(PreparationLength.values, raw['length']) ?? defaults.length,
      longPreparationMonths:
          _integer(raw['longPreparationMonths']) ??
          defaults.longPreparationMonths,
      startDate: dateFromText(raw['startDate']),
      endDate: dateFromText(raw['endDate']),
      endsWithCompetition: raw['endsWithCompetition'] != false,
      level: _named(StandardLevel.values, raw['level']) ?? defaults.level,
      sex: _named(Sex.values, raw['sex']) ?? defaults.sex,
      bodyWeightKg: _decimal(raw['bodyWeightKg']) ?? defaults.bodyWeightKg,
      maxEntryMode:
          _named(MaxEntryMode.values, raw['maxEntryMode']) ??
          defaults.maxEntryMode,
      lifts: <StrengthLift, LiftResult>{
        for (final StrengthLift item in StrengthLift.values)
          item: _lift(
            lifts is Map ? lifts[item.name] : null,
            defaults.lift(item),
          ),
      },
      enduranceTests: <ProgramExercise, int>{
        for (final ProgramExercise exercise in ProgramExercise.values)
          exercise:
              _integer(tests is Map ? tests[exercise.name] : null) ??
              exercise.exampleTestResult,
      },
      verifiedStarts: <ProgramExercise, int>{
        for (final ProgramExercise exercise in ProgramExercise.values)
          exercise:
              _integer(verified is Map ? verified[exercise.name] : null) ?? 0,
      },
    ).normalized();
  }

  @override
  bool operator ==(Object other) {
    return other is ProgramInputs &&
        other.length == length &&
        other.longPreparationMonths == longPreparationMonths &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.endsWithCompetition == endsWithCompetition &&
        other.level == level &&
        other.sex == sex &&
        other.bodyWeightKg == bodyWeightKg &&
        other.maxEntryMode == maxEntryMode &&
        StrengthLift.values.every(
          (StrengthLift item) => other.lift(item) == lift(item),
        ) &&
        ProgramExercise.values.every(
          (ProgramExercise item) =>
              other.testResult(item) == testResult(item) &&
              other.verifiedStarts[item] == verifiedStarts[item],
        );
  }

  @override
  int get hashCode => Object.hash(
    length,
    longPreparationMonths,
    startDate,
    endDate,
    endsWithCompetition,
    level,
    sex,
    bodyWeightKg,
    maxEntryMode,
    Object.hashAll(StrengthLift.values.map(lift)),
    Object.hashAll(ProgramExercise.values.map(testResult)),
    Object.hashAll(
      ProgramExercise.values.map((ProgramExercise e) => verifiedStarts[e]),
    ),
  );
}

double _bodyWeight(double value) {
  // The HTML treats an empty or zero weight as the example value.
  if (!value.isFinite || value == 0) {
    return ProgramInputs.defaultBodyWeightKg;
  }
  return value < ProgramInputs.minimumBodyWeightKg
      ? ProgramInputs.minimumBodyWeightKg
      : value;
}

LiftResult _lift(Object? raw, LiftResult fallback) {
  if (raw is! Map) {
    return fallback;
  }
  return LiftResult(
    loadKg: _decimal(raw['loadKg']) ?? fallback.loadKg,
    repetitions: _integer(raw['repetitions']) ?? fallback.repetitions,
  );
}

T? _named<T extends Enum>(List<T> values, Object? name) {
  return name is String ? values.asNameMap()[name] : null;
}

double? _decimal(Object? raw) => raw is num ? raw.toDouble() : null;

int? _integer(Object? raw) => raw is int ? raw : null;
