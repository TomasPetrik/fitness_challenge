import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';

/// What chapter 9.7.1 of the program says about the next week of an exercise.
enum WeeklyDecision { goOn, hold, reduce }

/// The decision for every exercise that can be compared with an earlier week.
final class WeeklyAdvice {
  const WeeklyAdvice({
    this.goOn = const <ProgressMetric>[],
    this.hold = const <ProgressMetric>[],
    this.reduce = const <ProgressMetric>[],
  });

  /// Lifts and EMOM exercises of the running program.
  factory WeeklyAdvice.of(TrainingProgress progress) {
    final int? week = progress.week;
    if (week == null) {
      return const WeeklyAdvice();
    }
    final Map<WeeklyDecision, List<ProgressMetric>> found =
        <WeeklyDecision, List<ProgressMetric>>{
          for (final WeeklyDecision decision in WeeklyDecision.values)
            decision: <ProgressMetric>[],
        };
    for (final ProgressSection section in progress.sections) {
      for (final ProgressMetric metric in section.metrics) {
        if (weeklyDecision(metric, week) case final WeeklyDecision decision) {
          found[decision]!.add(metric);
        }
      }
    }
    return WeeklyAdvice(
      goOn: found[WeeklyDecision.goOn]!,
      hold: found[WeeklyDecision.hold]!,
      reduce: found[WeeklyDecision.reduce]!,
    );
  }

  final List<ProgressMetric> goOn;
  final List<ProgressMetric> hold;
  final List<ProgressMetric> reduce;

  bool get isEmpty => goOn.isEmpty && hold.isEmpty && reduce.isEmpty;
}

/// Smallest change that counts: half a kilogram, or one repetition.
const double _smallestChange = 0.5;

/// Deadlift and squat take turns, so a result two weeks old still counts.
const int _freshWeeks = 2;

/// Null when the exercise has no result from two weeks to compare.
///
/// The best result of a week stands for it. While it keeps up with the plan
/// the athlete goes on: a heavier load with fewer repetitions lowers the
/// estimated maximum a little although everything goes as planned.
WeeklyDecision? weeklyDecision(ProgressMetric metric, int week) {
  if (metric.topic != ProgressTopic.estimatedMax &&
      metric.topic != ProgressTopic.emomReps) {
    return null;
  }
  final List<ProgressPoint> weeks = _bestOfWeeks(metric.points);
  if (weeks.length < 2 || weeks.last.week! < week - _freshWeeks) {
    return null;
  }
  final ProgressVerdict? verdict = weeks.last.verdict;
  final _Trend last = _trend(weeks[weeks.length - 2], weeks.last);
  if (last == _Trend.up ||
      verdict == ProgressVerdict.within ||
      verdict == ProgressVerdict.above) {
    return WeeklyDecision.goOn;
  }
  final bool fellBefore =
      weeks.length > 2 &&
      _trend(weeks[weeks.length - 3], weeks[weeks.length - 2]) == _Trend.down;
  return last == _Trend.down && fellBefore
      ? WeeklyDecision.reduce
      : WeeklyDecision.hold;
}

enum _Trend { up, flat, down }

/// A fall the plan asked for, such as an easier week, is not a fall.
_Trend _trend(ProgressPoint before, ProgressPoint after) {
  final double change = after.value - before.value;
  if (change >= _smallestChange) {
    return _Trend.up;
  }
  final ProgressTarget? from = before.target;
  final ProgressTarget? to = after.target;
  final bool isPlanned = from != null && to != null && to.high < from.high;
  return change <= -_smallestChange && !isPlanned ? _Trend.down : _Trend.flat;
}

List<ProgressPoint> _bestOfWeeks(List<ProgressPoint> points) {
  final Map<int, ProgressPoint> best = <int, ProgressPoint>{};
  for (final ProgressPoint point in points) {
    if (point.week case final int week) {
      final ProgressPoint? other = best[week];
      if (other == null || point.value > other.value) {
        best[week] = point;
      }
    }
  }
  final List<int> weeks = best.keys.toList()..sort();
  return <ProgressPoint>[for (final int week in weeks) best[week]!];
}
