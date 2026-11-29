import 'package:fitness_challenge/features/history/domain/saved_training.dart';

Map<String, Object> trainingPayload(SavedTraining training) {
  return <String, Object>{
    'id': training.id,
    'started_at': training.startedAt.toUtc().toIso8601String(),
    'ended_at': training.endedAt.toUtc().toIso8601String(),
    'samples': <Map<String, Object>>[
      for (final sample in training.samples)
        <String, Object>{
          't': sample.timestamp.toUtc().toIso8601String(),
          'bpm': sample.bpm,
        },
    ],
  };
}
