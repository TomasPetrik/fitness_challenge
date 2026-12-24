/// Repetitions set by one week of the training program.
class SpeedFitPlan {
  const SpeedFitPlan({required this.repetitions});

  static const int maximumAttempts = 5;
  static const int maximumRepetitions = 99;

  /// Repetitions at each of the three stops, one number for each attempt.
  final List<int> repetitions;

  Map<String, Object?> toJson() {
    return <String, Object?>{'repetitions': repetitions};
  }

  /// Null when any attempt is missing a usable count.
  static SpeedFitPlan? tryParse(Object? raw) {
    final Object? counts = raw is Map ? raw['repetitions'] : null;
    if (counts is! List || counts.isEmpty || counts.length > maximumAttempts) {
      return null;
    }
    final List<int> repetitions = <int>[
      for (final Object? count in counts)
        if (count is int && count >= 1 && count <= maximumRepetitions) count,
    ];
    return repetitions.length == counts.length
        ? SpeedFitPlan(repetitions: repetitions)
        : null;
  }
}
