/// The training a finished session belongs to.
enum TrainingKind { gold, emom, speedFit }

extension TrainingKindLabel on TrainingKind {
  String get label => switch (this) {
    TrainingKind.gold => 'Fitness Challenge Gold',
    TrainingKind.emom => 'EMOM',
    TrainingKind.speedFit => 'Speed Fit',
  };

  static TrainingKind parse(Object? raw) {
    return switch (raw) {
      'emom' => TrainingKind.emom,
      'speedFit' => TrainingKind.speedFit,
      _ => TrainingKind.gold,
    };
  }
}
