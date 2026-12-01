/// The training a finished session belongs to.
enum TrainingKind {
  gold,
  silver,
  bronze,
  emom,
  speedFit,
  cardio,
  strength,
  lightCardio,
}

extension TrainingKindLabel on TrainingKind {
  String get label => switch (this) {
    TrainingKind.gold => 'Fitness Challenge Gold',
    TrainingKind.silver => 'Fitness Challenge Silver',
    TrainingKind.bronze => 'Fitness Challenge Bronze',
    TrainingKind.emom => 'EMOM',
    TrainingKind.speedFit => 'Speed Fit',
    TrainingKind.cardio => 'Cardio intervals',
    TrainingKind.strength => 'Strength',
    TrainingKind.lightCardio => 'Light cardio',
  };

  static TrainingKind parse(Object? raw) {
    return switch (raw) {
      'silver' => TrainingKind.silver,
      'bronze' => TrainingKind.bronze,
      'emom' => TrainingKind.emom,
      'speedFit' => TrainingKind.speedFit,
      'cardio' => TrainingKind.cardio,
      'strength' => TrainingKind.strength,
      'lightCardio' => TrainingKind.lightCardio,
      _ => TrainingKind.gold,
    };
  }
}

/// The standard a person wants to progress in. EMOM uses its six exercises.
enum TrainingStandard { gold, silver, bronze }

extension TrainingStandardLabel on TrainingStandard {
  String get shortLabel => switch (this) {
    TrainingStandard.gold => 'Gold',
    TrainingStandard.silver => 'Silver',
    TrainingStandard.bronze => 'Bronze',
  };

  String get label => switch (this) {
    TrainingStandard.gold => 'Fitness Challenge Gold',
    TrainingStandard.silver => 'Fitness Challenge Silver',
    TrainingStandard.bronze => 'Fitness Challenge Bronze',
  };

  TrainingKind get kind => switch (this) {
    TrainingStandard.gold => TrainingKind.gold,
    TrainingStandard.silver => TrainingKind.silver,
    TrainingStandard.bronze => TrainingKind.bronze,
  };

  static TrainingStandard parse(Object? raw) {
    return switch (raw) {
      'silver' => TrainingStandard.silver,
      'bronze' => TrainingStandard.bronze,
      _ => TrainingStandard.gold,
    };
  }
}
