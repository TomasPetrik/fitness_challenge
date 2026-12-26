import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// Gold, Silver, and Bronze. Each standard is six exercises.
enum StandardLevel { gold, silver, bronze }

enum StandardMove {
  goldChin,
  goldSquatPull,
  goldDips,
  goldLunge,
  goldToes,
  goldBurpee,
  silverRow,
  silverHexSquat,
  silverBenchDip,
  silverLunge,
  silverSitUp,
  silverSnatch,
  bronzeChin,
  bronzeSquat,
  bronzePushUp,
  bronzeLunge,
  bronzeSitUp,
  bronzeSwing,
  strengthChin,
  strengthDip,
  strengthDeadlift,
  strengthSquat,
  speedFitPullUp,
  speedFitLunge,
}

/// Heavy pulls, dips, and the lower-body lifts. Not an EMOM standard.
const List<StandardMove> strengthMoves = <StandardMove>[
  StandardMove.strengthChin,
  StandardMove.strengthDip,
  StandardMove.strengthDeadlift,
  StandardMove.strengthSquat,
];

/// The three stops on the Speed Fit course. Ten repetitions each.
const List<StandardMove> speedFitMoves = <StandardMove>[
  StandardMove.goldBurpee,
  StandardMove.speedFitPullUp,
  StandardMove.speedFitLunge,
];

/// The standard a training simulates. Null for the other trainings.
StandardLevel? standardLevelOf(TrainingKind kind) => switch (kind) {
  TrainingKind.gold => StandardLevel.gold,
  TrainingKind.silver => StandardLevel.silver,
  TrainingKind.bronze => StandardLevel.bronze,
  _ => null,
};

extension StandardLevelMoves on StandardLevel {
  TrainingKind get kind => switch (this) {
    StandardLevel.gold => TrainingKind.gold,
    StandardLevel.silver => TrainingKind.silver,
    StandardLevel.bronze => TrainingKind.bronze,
  };

  List<StandardMove> get moves => switch (this) {
    StandardLevel.gold => const <StandardMove>[
      StandardMove.goldChin,
      StandardMove.goldSquatPull,
      StandardMove.goldDips,
      StandardMove.goldLunge,
      StandardMove.goldToes,
      StandardMove.goldBurpee,
    ],
    StandardLevel.silver => const <StandardMove>[
      StandardMove.silverRow,
      StandardMove.silverHexSquat,
      StandardMove.silverBenchDip,
      StandardMove.silverLunge,
      StandardMove.silverSitUp,
      StandardMove.silverSnatch,
    ],
    StandardLevel.bronze => const <StandardMove>[
      StandardMove.bronzeChin,
      StandardMove.bronzeSquat,
      StandardMove.bronzePushUp,
      StandardMove.bronzeLunge,
      StandardMove.bronzeSitUp,
      StandardMove.bronzeSwing,
    ],
  };
}
