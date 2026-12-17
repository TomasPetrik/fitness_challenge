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

  /// GoRouter path for [TrainingSessionPage]. Survives router refresh; do not
  /// rely on [GoRouterState.extra] alone.
  String get sessionPath => '/training/$name';

  /// Resolves the session kind from the route path and optional navigation extra.
  static TrainingKind fromSessionRoute({
    Object? extra,
    String? pathKind,
  }) {
    if (extra is TrainingKind) {
      return extra;
    }
    return parse(pathKind);
  }

  /// A strength session the server once stored as gold still carries its lifts.
  static TrainingKind parseStored(
    Object? raw, {
    List<String> weights = const <String>[],
    List<List<int?>> setReps = const <List<int?>>[],
    List<String> moves = const <String>[],
  }) {
    final parsed = parse(raw);
    if (parsed != TrainingKind.gold ||
        !_hasStrengthWork(weights, setReps, moves)) {
      return parsed;
    }
    return TrainingKind.strength;
  }

  /// A later copy that only carries the gold default must not replace a
  /// specific kind already stored for the same session.
  static TrainingKind keepSpecific(TrainingKind stored, TrainingKind incoming) {
    if (incoming == TrainingKind.gold && stored != TrainingKind.gold) {
      return stored;
    }
    return incoming;
  }
}

bool _hasStrengthWork(
  List<String> weights,
  List<List<int?>> setReps,
  List<String> moves,
) {
  if (weights.any((String weight) => weight.trim().isNotEmpty)) {
    return true;
  }
  if (setReps.isNotEmpty) {
    return true;
  }
  return moves.any((String move) => move.startsWith('strength'));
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
