/// The training a finished session belongs to.
enum TrainingKind { gold, emom }

extension TrainingKindLabel on TrainingKind {
  String get label => switch (this) {
    TrainingKind.gold => 'Fitness Challenge Gold',
    TrainingKind.emom => 'EMOM',
  };

  static TrainingKind parse(Object? raw) {
    return raw == 'emom' ? TrainingKind.emom : TrainingKind.gold;
  }
}
