/// Work or the rest that follows it.
enum EffortPhase { work, rest }

/// One uninterrupted stretch of work or rest inside a saved training.
///
/// The clock is the phone's, so a pause splits the stretch. [prescribedSeconds]
/// is the length the timer was set to. A strength set has no fixed clock, so
/// that value is the stretch that was actually done.
final class EffortSpan {
  const EffortSpan({
    required this.phase,
    required this.exercise,
    required this.round,
    required this.startedAt,
    required this.endedAt,
    required this.prescribedSeconds,
  });

  final EffortPhase phase;

  /// Zero-based exercise, or the station of a Gold, Silver, or Bronze round.
  final int exercise;

  /// Zero-based set or EMOM minute. A standard round keeps this at zero.
  final int round;
  final DateTime startedAt;
  final DateTime endedAt;
  final int prescribedSeconds;

  bool get isWork => phase == EffortPhase.work;

  Duration get length => endedAt.difference(startedAt);

  Map<String, Object> toJson() {
    return <String, Object>{
      'phase': phase.name,
      'exercise': exercise,
      'round': round,
      'startedAt': startedAt.toUtc().toIso8601String(),
      'endedAt': endedAt.toUtc().toIso8601String(),
      'prescribedSeconds': prescribedSeconds,
    };
  }

  static EffortSpan? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final Map<String, dynamic> json = Map<String, dynamic>.from(raw);
    final String? phaseName = json['phase'] as String?;
    final Object? exercise = json['exercise'];
    final Object? round = json['round'];
    final Object? started = json['startedAt'] ?? json['started_at'];
    final Object? ended = json['endedAt'] ?? json['ended_at'];
    final Object? prescribed =
        json['prescribedSeconds'] ?? json['prescribed_seconds'];
    final EffortPhase? phase = switch (phaseName) {
      'work' => EffortPhase.work,
      'rest' => EffortPhase.rest,
      _ => null,
    };
    if (phase == null ||
        exercise is! int ||
        round is! int ||
        started is! String ||
        ended is! String ||
        prescribed is! int) {
      return null;
    }
    return EffortSpan(
      phase: phase,
      exercise: exercise,
      round: round,
      startedAt: DateTime.parse(started),
      endedAt: DateTime.parse(ended),
      prescribedSeconds: prescribed,
    );
  }
}
