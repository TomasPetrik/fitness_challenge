import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

sealed class TrainingSessionState {
  const TrainingSessionState();
}

final class TrainingSessionIdle extends TrainingSessionState {
  const TrainingSessionIdle();
}

final class TrainingSessionRecording extends TrainingSessionState {
  const TrainingSessionRecording({
    required this.startedAt,
    required this.samples,
  });

  final DateTime startedAt;
  final List<HeartRateMeasurement> samples;
}

final class TrainingSessionFinished extends TrainingSessionState {
  const TrainingSessionFinished({
    required this.startedAt,
    required this.endedAt,
    required this.samples,
    this.exerciseCount = 0,
    this.kind = TrainingKind.gold,
  });

  final DateTime startedAt;
  final DateTime endedAt;
  final List<HeartRateMeasurement> samples;

  /// EMOM exercises in the session that just ended. Zero for other trainings.
  final int exerciseCount;
  final TrainingKind kind;

  Duration get duration => endedAt.difference(startedAt);
}
