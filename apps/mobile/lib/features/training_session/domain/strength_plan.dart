import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';

/// Pull-up, dip, and either a deadlift or a squat.
class StrengthPlan {
  const StrengthPlan({
    required this.third,
    required this.sets,
    required this.setLength,
    required this.setRest,
    required this.exerciseRest,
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
