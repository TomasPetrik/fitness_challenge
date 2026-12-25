import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';

/// Local calendar day of a training.
DateTime trainingDay(DateTime startedAt) {
  final DateTime local = startedAt.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Speed Fit attempts of one [day], oldest first.
List<TrainingSummary> speedFitAttemptsOn(
  Iterable<TrainingSummary> trainings,
  DateTime day,
) {
  return <TrainingSummary>[
    for (final TrainingSummary training in trainings)
      if (training.kind == TrainingKind.speedFit &&
          trainingDay(training.startedAt) == day)
        training,
  ]..sort(
    (TrainingSummary a, TrainingSummary b) =>
        a.startedAt.compareTo(b.startedAt),
  );
}

/// Rows of the history. Every attempt is stored as its own training, so the
/// Speed Fit attempts of a day share one row, oldest first. Any other training
/// has a row of its own.
///
/// The shared row stands where its first attempt was.
List<List<TrainingSummary>> historyRows(List<TrainingSummary> trainings) {
  final Map<DateTime, List<TrainingSummary>> attempts =
      <DateTime, List<TrainingSummary>>{};
  final List<List<TrainingSummary>> rows = <List<TrainingSummary>>[];
  for (final TrainingSummary training in trainings) {
    if (training.kind != TrainingKind.speedFit) {
      rows.add(<TrainingSummary>[training]);
      continue;
    }
    final DateTime day = trainingDay(training.startedAt);
    final List<TrainingSummary> sameDay = attempts.putIfAbsent(
      day,
      () => speedFitAttemptsOn(trainings, day),
    );
    if (sameDay.first.id == training.id) {
      rows.add(sameDay);
    }
  }
  return rows;
}

/// The attempt before the one that started at [startedAt], on the same day.
TrainingSummary? previousSpeedFitAttempt(
  Iterable<TrainingSummary> trainings,
  DateTime startedAt,
) {
  TrainingSummary? previous;
  for (final TrainingSummary attempt in speedFitAttemptsOn(
    trainings,
    trainingDay(startedAt),
  )) {
    if (attempt.startedAt.isBefore(startedAt)) {
      previous = attempt;
    }
  }
  return previous;
}

/// How much longer [current] took. Negative means faster.
///
/// Compares whole tenths, so it equals the difference of the shown times.
Duration speedFitDifference(Duration current, Duration previous) {
  return Duration(
    milliseconds:
        (current.inMilliseconds ~/ 100 - previous.inMilliseconds ~/ 100) * 100,
  );
}

/// `00:42.3`
String speedFitClock(Duration duration) {
  final String minutes = duration.inMinutes
      .remainder(60)
      .toString()
      .padLeft(2, '0');
  final String seconds = duration.inSeconds
      .remainder(60)
      .toString()
      .padLeft(2, '0');
  final int tenths = duration.inMilliseconds.remainder(1000) ~/ 100;
  return '$minutes:$seconds.$tenths';
}
