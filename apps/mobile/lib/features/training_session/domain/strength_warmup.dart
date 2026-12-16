import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';

/// One warmup set shown before working sets on a strength lift.
class StrengthWarmupSet {
  const StrengthWarmupSet({
    required this.repetitions,
    this.addedLoadKg,
  });

  /// Additional weight only. Null means bodyweight / no added load.
  final int repetitions;
  final int? addedLoadKg;

  bool get bodyweightOnly => addedLoadKg == null || addedLoadKg == 0;

  @override
  bool operator ==(Object other) {
    return other is StrengthWarmupSet &&
        other.repetitions == repetitions &&
        other.addedLoadKg == addedLoadKg;
  }

  @override
  int get hashCode => Object.hash(repetitions, addedLoadKg);
}

/// Fraction of today's planned working load for one warmup set.
class StrengthWarmupFraction {
  const StrengthWarmupFraction({
    required this.repetitions,
    required this.fraction,
  });

  final int repetitions;
  final double fraction;
}

int strengthWarmupRoundKg(double kilograms, StandardMove move) {
  final step = _warmupStepKg(move);
  if (kilograms <= 0) {
    return 0;
  }
  final rounded = (kilograms / step).round() * step;
  return rounded < 0 ? 0 : rounded;
}

List<StrengthWarmupSet> strengthWarmupSets(
  StandardMove move,
  double plannedLoadKg,
) {
  final scheme = _warmupScheme(move);
  return <StrengthWarmupSet>[
    for (final part in scheme)
      if (part.fraction <= 0)
        StrengthWarmupSet(repetitions: part.repetitions)
      else
        StrengthWarmupSet(
          repetitions: part.repetitions,
          addedLoadKg: strengthWarmupRoundKg(
            plannedLoadKg * part.fraction,
            move,
          ),
        ),
  ];
}

int _warmupStepKg(StandardMove move) {
  return switch (move) {
    StandardMove.strengthChin || StandardMove.strengthDip => 5,
    StandardMove.strengthDeadlift || StandardMove.strengthSquat => 10,
    _ => 5,
  };
}

List<StrengthWarmupFraction> _warmupScheme(StandardMove move) {
  return switch (move) {
    StandardMove.strengthChin => const <StrengthWarmupFraction>[
      StrengthWarmupFraction(repetitions: 3, fraction: 0),
      StrengthWarmupFraction(repetitions: 3, fraction: 0.5),
    ],
    StandardMove.strengthDip => const <StrengthWarmupFraction>[
      StrengthWarmupFraction(repetitions: 5, fraction: 0),
      StrengthWarmupFraction(repetitions: 5, fraction: 0.25),
      StrengthWarmupFraction(repetitions: 3, fraction: 0.5),
    ],
    StandardMove.strengthDeadlift || StandardMove.strengthSquat =>
      const <StrengthWarmupFraction>[
        StrengthWarmupFraction(repetitions: 5, fraction: 1 / 3),
        StrengthWarmupFraction(repetitions: 4, fraction: 2 / 3),
      ],
    _ => const <StrengthWarmupFraction>[],
  };
}