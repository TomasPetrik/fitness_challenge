import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// Peak heart rate of one effort, and how far it falls in the minute after it.
///
/// An effort is one EMOM minute, one strength set, one interval, or one station
/// of a standard. The peak can land after the repetitions are already done, so
/// the window runs on into the rest.
///
/// Every training measures the drop 60 seconds after the effort ended. EMOM is
/// the exception: the next minute is work again, so its drop ends right before
/// it.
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

  /// Peak minus the pulse 60 seconds after the effort, or before the next EMOM
  /// minute. Missing when the rest was shorter, or nothing was measured then.
  final int? drop;
}

const Duration _boundary = Duration(seconds: 15);

/// How long after an effort the recovered pulse is read.
const Duration recoveryLength = Duration(seconds: 60);

/// A one-minute rest can end a moment sooner on the clock of the phone.
const Duration _earlyStart = Duration(seconds: 5);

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
  final bool isEmom = training.kind == TrainingKind.emom;
  final List<BoutPulse> pulses = <BoutPulse>[];
  for (var index = 0; index < bouts.length; index++) {
    final DateTime start = _start(bouts[index]);
    final DateTime workEnd = _end(bouts[index]);
    final DateTime? next = index + 1 < bouts.length
        ? _start(bouts[index + 1])
        : null;
    final DateTime? recovered = isEmom ? next : _recoveredAt(workEnd, next);
    final int? peak = _peak(
      training.samples,
      start,
      recovered ?? next ?? workEnd,
    );
    if (peak == null) {
      continue;
    }
    final int? after = recovered == null
        ? null
        : _nearest(training.samples, recovered);
    pulses.add(
      BoutPulse(
        exercise: bouts[index].first.exercise,
        round: bouts[index].first.round,
        startedAt: start,
        peak: peak,
        drop: after == null ? null : peak - after,
      ),
    );
  }
  return pulses;
}

/// Null when the [next] effort began before the minute passed.
DateTime? _recoveredAt(DateTime workEnd, DateTime? next) {
  final DateTime minute = workEnd.add(recoveryLength);
  if (next == null || !next.isBefore(minute)) {
    return minute;
  }
  return next.isBefore(minute.subtract(_earlyStart)) ? null : next;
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
  int? peak;
  for (final HeartRateMeasurement sample in samples) {
    if (sample.timestamp.isBefore(start) || !sample.timestamp.isBefore(end)) {
      continue;
    }
    if (peak == null || sample.bpm > peak) {
      peak = sample.bpm;
    }
  }
  return peak;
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
