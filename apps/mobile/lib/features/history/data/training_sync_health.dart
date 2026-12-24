import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';

/// True when the session logged work but every sample is zero (bad strap / bug).
bool hasCorruptHeartSamples(SavedTraining training) {
  if (training.samples.isEmpty || training.effortSpans.isEmpty) {
    return false;
  }
  final bool anyWork = training.effortSpans.any(
    (EffortSpan span) => span.isWork,
  );
  if (!anyWork) {
    return false;
  }
  return training.samples.every((sample) => sample.bpm <= 0);
}

/// Server copy clearly replaces a broken local heart-rate log.
bool remoteReplacesCorruptHeart(
  SavedTraining local,
  SavedTraining remote,
) {
  if (!hasCorruptHeartSamples(local)) {
    return false;
  }
  if (remote.samples.isEmpty) {
    return false;
  }
  final int remoteMax = remote.maxBpm ?? 0;
  return remoteMax > 0 && remote.samples.length >= local.samples.length;
}