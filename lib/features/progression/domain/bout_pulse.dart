import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';

/// Peak heart rate of one effort, and the drop before the next one starts.
///
/// An effort is one EMOM minute, one strength set, or one station of a
/// standard. The window runs from its start to the start of the next effort,
/// so the peak can land after the repetitions are already done. The last
/// effort uses the end of a following cooldown rest instead, when one exists.
final class BoutPulse {
  const BoutPulse({
    required this.exercise,
    required this.round,
    required this.startedAt,
    required this.peak,
    this.drop,
  });

  final int exercise;
  final int round;
  final DateTime startedAt;
  final int peak;

  /// Peak minus the pulse at the start of the next effort.
  /// On the last effort, the pulse at the end of a following cooldown.
  /// Missing when that effort ends the session.
  final int? drop;
}

const Duration _boundary = Duration(seconds: 15);

List<BoutPulse> boutPulses(SavedTraining training) {
  if (training.samples.isEmpty || training.effortSpans.isEmpty) {
    return const <BoutPulse>[];
  }
  final Map<String, List<EffortSpan>> grouped = <String, List<EffortSpan>>{};
  for (final EffortSpan span in training.effortSpans) {
    if (!span.isWork) {
      continue;
    }
    (grouped['${span.exercise}:${span.round}'] ??= <EffortSpan>[]).add(span);
  }
  final List<List<EffortSpan>> bouts = grouped.values.toList()
    ..sort((List<EffortSpan> a, List<EffortSpan> b) {
      final int byTime = _start(a).compareTo(_start(b));
      if (byTime != 0) {
        return byTime;
      }
      final int byExercise = a.first.exercise.compareTo(b.first.exercise);
      if (byExercise != 0) {
        return byExercise;
      }
      return a.first.round.compareTo(b.first.round);
    });
  final List<BoutPulse> pulses = <BoutPulse>[];
  for (var index = 0; index < bouts.length; index++) {
    final DateTime start = _start(bouts[index]);
    final DateTime workEnd = _end(bouts[index]);
    final bool hasNext = index + 1 < bouts.length;
    final DateTime end = hasNext
        ? _start(bouts[index + 1])
        : _cooldownEnd(training, bouts[index], workEnd);
    final int? peak = _peak(training.samples, start, end);
    if (peak == null) {
      continue;
    }
    int? drop;
    if (hasNext || end.isAfter(workEnd)) {
      final int? next = _nearest(training.samples, end);
      if (next != null) {
        drop = peak - next;
      }
    }
    pulses.add(
      BoutPulse(
        exercise: bouts[index].first.exercise,
        round: bouts[index].first.round,
        startedAt: start,
        peak: peak,
        drop: drop,
      ),
    );
  }
  return pulses;
}

DateTime _start(List<EffortSpan> spans) {
  var start = spans.first.startedAt;
  for (final EffortSpan span in spans.skip(1)) {
    if (span.startedAt.isBefore(start)) {
      start = span.startedAt;
    }
  }
  return start;
}

/// End of the rest that follows the last effort, or [workEnd] when it has none.
DateTime _cooldownEnd(
  SavedTraining training,
  List<EffortSpan> bout,
  DateTime workEnd,
) {
  var end = workEnd;
  final int exercise = bout.first.exercise;
  final int round = bout.first.round;
  for (final EffortSpan span in training.effortSpans) {
    if (span.isWork || span.exercise != exercise || span.round != round) {
      continue;
    }
    if (span.startedAt.isBefore(workEnd) || !span.endedAt.isAfter(end)) {
      continue;
    }
    end = span.endedAt;
  }
  return end;
}

DateTime _end(List<EffortSpan> spans) {
  var end = spans.first.endedAt;
  for (final EffortSpan span in spans.skip(1)) {
    if (span.endedAt.isAfter(end)) {
      end = span.endedAt;
    }
  }
  return end;
}

int? _peak(List<HeartRateMeasurement> samples, DateTime start, DateTime end) {
  return _peakSample(samples, start, end)?.bpm;
}

HeartRateMeasurement? _peakSample(
  List<HeartRateMeasurement> samples,
  DateTime start,
  DateTime end,
) {
  HeartRateMeasurement? peak;
  for (final HeartRateMeasurement sample in samples) {
    if (sample.timestamp.isBefore(start) || !sample.timestamp.isBefore(end)) {
      continue;
    }
    if (peak == null || sample.bpm > peak.bpm) {
      peak = sample;
    }
  }
  return peak;
}

/// Pulse one minute after each effort's peak.
List<int> minuteFloors(SavedTraining training) {
  final List<int> floors = <int>[];
  for (final HeartRateMeasurement peak in _effortPeaks(training)) {
    final int? later = _nearest(
      training.samples,
      peak.timestamp.add(const Duration(minutes: 1)),
    );
    if (later == null) {
      continue;
    }
    floors.add(later);
  }
  return floors;
}

/// Lowest pulse after a peak and before the next peak starts to climb.
List<int> recoveryTroughs(SavedTraining training) {
  final List<HeartRateMeasurement> peaks = _effortPeaks(training);
  final List<int> troughs = <int>[];
  for (var index = 0; index < peaks.length; index++) {
    final DateTime after = peaks[index].timestamp;
    final DateTime? before = index + 1 < peaks.length
        ? peaks[index + 1].timestamp
        : null;
    int? low;
    for (final HeartRateMeasurement sample in training.samples) {
      if (!sample.timestamp.isAfter(after)) {
        continue;
      }
      if (before != null && !sample.timestamp.isBefore(before)) {
        continue;
      }
      if (low == null || sample.bpm < low) {
        low = sample.bpm;
      }
    }
    if (low != null) {
      troughs.add(low);
    }
  }
  return troughs;
}

List<HeartRateMeasurement> _effortPeaks(SavedTraining training) {
  if (training.samples.isEmpty || training.effortSpans.isEmpty) {
    return const <HeartRateMeasurement>[];
  }
  final Map<String, List<EffortSpan>> grouped = <String, List<EffortSpan>>{};
  for (final EffortSpan span in training.effortSpans) {
    if (!span.isWork) {
      continue;
    }
    (grouped['${span.exercise}:${span.round}'] ??= <EffortSpan>[]).add(span);
  }
  final List<List<EffortSpan>> bouts = grouped.values.toList()
    ..sort(
      (List<EffortSpan> a, List<EffortSpan> b) =>
          _start(a).compareTo(_start(b)),
    );
  final List<HeartRateMeasurement> peaks = <HeartRateMeasurement>[];
  for (var index = 0; index < bouts.length; index++) {
    final DateTime start = _start(bouts[index]);
    final DateTime workEnd = _end(bouts[index]);
    final bool hasNext = index + 1 < bouts.length;
    final DateTime end = hasNext
        ? _start(bouts[index + 1])
        : _cooldownEnd(training, bouts[index], workEnd);
    final HeartRateMeasurement? peak = _peakSample(
      training.samples,
      start,
      end,
    );
    if (peak != null) {
      peaks.add(peak);
    }
  }
  return peaks;
}

int? _nearest(List<HeartRateMeasurement> samples, DateTime instant) {
  HeartRateMeasurement? best;
  Duration? gap;
  for (final HeartRateMeasurement sample in samples) {
    final Duration distance = sample.timestamp.difference(instant).abs();
    if (distance > _boundary) {
      continue;
    }
    if (gap == null || distance < gap) {
      best = sample;
      gap = distance;
    }
  }
  return best?.bpm;
}
