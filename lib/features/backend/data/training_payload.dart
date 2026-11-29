import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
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
    if (training.isDeleted) 'deleted': true,
  };
}

SavedTraining? trainingFromApi(Map<String, Object?> json) {
  final id = json['id'];
  final started = json['started_at'];
  final ended = json['ended_at'];
  if (id is! String || started is! String || ended is! String) {
    return null;
  }
  final samples = <HeartRateMeasurement>[];
  final rawSamples = json['samples'];
  if (rawSamples is List) {
    for (final item in rawSamples) {
      if (item is! Map) {
        continue;
      }
      final sample = Map<String, Object?>.from(item);
      final at = sample['t'];
      final bpm = sample['bpm'];
      if (at is! String || bpm is! int) {
        continue;
      }
      samples.add(
        HeartRateMeasurement(bpm: bpm, timestamp: DateTime.parse(at)),
      );
    }
  }
  DateTime? deletedAt;
  final rawDeleted = json['deleted_at'];
  if (rawDeleted is String && rawDeleted.isNotEmpty) {
    deletedAt = DateTime.parse(rawDeleted);
  }
  return SavedTraining(
    id: id,
    startedAt: DateTime.parse(started),
    endedAt: DateTime.parse(ended),
    deletedAt: deletedAt,
    samples: List<HeartRateMeasurement>.unmodifiable(samples),
  );
}
