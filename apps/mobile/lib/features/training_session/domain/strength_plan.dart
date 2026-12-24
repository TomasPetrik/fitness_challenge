import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';

/// Working loads taken from one week of the training program.
class StrengthProgramLoads {
  const StrengthProgramLoads({
    required this.week,
    required this.setAt,
    required this.loadsKg,
  });

  /// Week of the whole preparation, from 1.
  final int week;

  /// A training recorded later knows the load better than the program.
  final DateTime setAt;

  /// Added load for pull-ups and dips. Zero means body weight only.
  final Map<StandardMove, double> loadsKg;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'week': week,
      'setAt': setAt.toUtc().toIso8601String(),
      'loadsKg': <String, Object?>{
        for (final MapEntry<StandardMove, double> entry in loadsKg.entries)
          entry.key.name: entry.value,
      },
    };
  }

  static StrengthProgramLoads? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final Object? week = raw['week'];
    final Object? setAt = raw['setAt'];
    final Object? loads = raw['loadsKg'];
    final DateTime? time = setAt is String ? DateTime.tryParse(setAt) : null;
    if (week is! int || week < 1 || time == null || loads is! Map) {
      return null;
    }
    return StrengthProgramLoads(
      week: week,
      setAt: time.toLocal(),
      loadsKg: <StandardMove, double>{
        for (final StandardMove move in strengthMoves)
          if (loads[move.name] case final num kg when kg >= 0 && kg.isFinite)
            move: kg.toDouble(),
      },
    );
  }
}

/// Pull-up, dip, and either a deadlift or a squat.
class StrengthPlan {
  const StrengthPlan({
    required this.third,
    required this.sets,
    required this.setLength,
    required this.setRest,
    required this.exerciseRest,
    this.program,
  });

  static const int exerciseCount = AdvancedTimer.strengthExerciseCount;
  static const int defaultSets = 5;
  static const Duration defaultSetLength = Duration(seconds: 30);
  static const Duration defaultRest = Duration(minutes: 3);

  /// Deadlift or squat. The first two lifts stay fixed.
  final StandardMove third;
  final int sets;
  final Duration setLength;
  final Duration setRest;
  final Duration exerciseRest;

  /// Null until a week of the training program is set.
  final StrengthProgramLoads? program;

  List<StandardMove> get moves => <StandardMove>[
    StandardMove.strengthChin,
    StandardMove.strengthDip,
    third,
  ];

  StandardMove? moveAt(int exerciseNumber) {
    final index = exerciseNumber - 1;
    final lifts = moves;
    if (index < 0 || index >= lifts.length) {
      return null;
    }
    return lifts[index];
  }

  Duration get length {
    return strengthSessionLength(
      exercises: exerciseCount,
      sets: sets,
      setLength: setLength,
      setRest: setRest,
      exerciseRest: exerciseRest,
    );
  }

  static StrengthPlan standard() {
    return const StrengthPlan(
      third: StandardMove.strengthDeadlift,
      sets: defaultSets,
      setLength: defaultSetLength,
      setRest: defaultRest,
      exerciseRest: defaultRest,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'third': third.name,
      'sets': sets,
      'setSeconds': setLength.inSeconds,
      'setRestSeconds': setRest.inSeconds,
      'exerciseRestSeconds': exerciseRest.inSeconds,
      'program': ?program?.toJson(),
    };
  }

  static StrengthPlan? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final json = Map<String, dynamic>.from(raw);
    final third = _thirdNamed(json['third']);
    final sets = json['sets'];
    if (third == null || sets is! int) {
      return null;
    }
    return StrengthPlan(
      third: third,
      sets: sets.clamp(
        AdvancedTimer.minimumRounds,
        AdvancedTimer.maximumRounds,
      ),
      setLength: defaultSetLength,
      setRest: _span(json['setRestSeconds'], defaultRest),
      exerciseRest: _span(json['exerciseRestSeconds'], defaultRest),
      program: StrengthProgramLoads.tryParse(json['program']),
    );
  }
}

StandardMove? _thirdNamed(Object? name) {
  return switch (name) {
    'strengthDeadlift' => StandardMove.strengthDeadlift,
    'strengthSquat' => StandardMove.strengthSquat,
    _ => null,
  };
}

Duration _span(Object? seconds, Duration fallback) {
  if (seconds is! int || seconds <= 0) {
    return fallback;
  }
  final snapped = const AdvancedTimer().changeWork(Duration(seconds: seconds));
  return snapped.work;
}
