import 'dart:math' as math;

import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_competition.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';

enum ProgramDayStatus { rest, planned, missed, done }

/// A part of a day and how many of its trainings are done.
final class ProgramPartProgress {
  const ProgramPartProgress({required this.part, required this.done});

  final ProgramPart part;

  /// Never more than the part asks for.
  final int done;

  bool get isDone => done >= part.attempts;
}

final class ProgramDayProgress {
  const ProgramDayProgress({
    required this.week,
    required this.position,
    required this.date,
    required this.parts,
    required this.status,
    this.daysToCompetition,
  });

  final int week;
  final int position;
  final DateTime date;
  final List<ProgramPartProgress> parts;
  final ProgramDayStatus status;

  /// Null in a plan without a competition.
  final int? daysToCompetition;

  bool get isCompetition => daysToCompetition == 0;

  bool get _isFixed =>
      daysToCompetition != null && isFixedBeforeCompetition(daysToCompetition!);

  int get doneParts =>
      parts.where((ProgramPartProgress part) => part.isDone).length;

  bool get isStarted => parts.any((ProgramPartProgress part) => part.done > 0);

  /// A trained day and the last days before a competition stay in place.
  bool get canMove => !isStarted && !_isFixed;

  /// The training the start button opens.
  ProgramPart? get nextPart {
    for (final ProgramPartProgress progress in parts) {
      if (!progress.isDone) {
        return progress.part;
      }
    }
    return null;
  }
}

/// Compares the plan with the history. It does not matter whether a training
/// was opened from the plan or from the list: the same kind on the same day
/// counts.
final class ProgramProgress {
  ProgramProgress({
    required this.calendar,
    required Iterable<TrainingSummary> trainings,
    required DateTime now,
  }) : today = DateTime(now.year, now.month, now.day),
       _trainings = _byDate(trainings);

  final ProgramCalendar calendar;
  final DateTime today;
  final Map<DateTime, List<TrainingSummary>> _trainings;

  late final int currentWeek = calendar.weekAt(today);

  bool get isFinished => calendar.isOver(today);
  bool get hasStarted => currentWeek >= 1;

  /// Week shown to the athlete. Before the start it is the first one.
  int get shownWeek => currentWeek.clamp(1, calendar.weekCount);

  /// A new phase has begun and its training days are not chosen yet.
  bool get needsTrainingDays =>
      !isFinished && calendar.confirmedLayoutOf(shownWeek) == null;

  /// First week a changed placement can start from. A week that was already
  /// trained in keeps its days and numbers. Null in the last one.
  int? get editableWeek {
    if (isFinished) {
      return null;
    }
    final bool trained = week(
      shownWeek,
    ).any((ProgramDayProgress day) => day.isStarted);
    final int from = trained ? shownWeek + 1 : shownWeek;
    return from <= calendar.weekCount ? from : null;
  }

  List<ProgramDayProgress> week(int week) {
    return <ProgramDayProgress>[
      for (var position = 0; position < calendar.daysIn(week); position++)
        day(week, position),
    ];
  }

  ProgramDayProgress day(int week, int position) {
    final DateTime date = calendar.dateOf(week, position);
    final List<ProgramPartProgress> parts = <ProgramPartProgress>[
      for (final ProgramPart part in calendar.partsOf(week, position))
        ProgramPartProgress(part: part, done: _done(part, date)),
    ];
    return ProgramDayProgress(
      week: week,
      position: position,
      date: date,
      daysToCompetition: calendar.daysToCompetition(week, position),
      parts: parts,
      status: parts.isEmpty
          ? ProgramDayStatus.rest
          : parts.every((ProgramPartProgress part) => part.isDone)
          ? ProgramDayStatus.done
          : date.isBefore(today)
          ? ProgramDayStatus.missed
          : ProgramDayStatus.planned,
    );
  }

  /// Days with training done and planned over the whole preparation.
  late final ({int done, int total}) total = _total();

  ({int done, int total}) _total() {
    var done = 0;
    var total = 0;
    for (var number = 1; number <= calendar.weekCount; number++) {
      for (final ProgramDayProgress day in week(number)) {
        if (day.status != ProgramDayStatus.rest) {
          total++;
        }
        if (day.status == ProgramDayStatus.done) {
          done++;
        }
      }
    }
    return (done: done, total: total);
  }

  /// Days the training of [day] can change places with. The trained ones and
  /// those in the past stay where they are.
  List<ProgramDayProgress> moveTargets(ProgramDayProgress day) {
    if (!day.canMove || day.status == ProgramDayStatus.rest) {
      return const <ProgramDayProgress>[];
    }
    return <ProgramDayProgress>[
      for (final ProgramDayProgress other in week(day.week))
        if (other.position != day.position &&
            other.canMove &&
            !other.date.isBefore(today))
          other,
    ];
  }

  int _done(ProgramPart part, DateTime date) {
    final int count = (_trainings[date] ?? const <TrainingSummary>[])
        .where(
          (TrainingSummary training) =>
              _matches(part, training, calendar.inputs.level),
        )
        .length;
    return math.min(count, part.attempts);
  }

  static bool _matches(
    ProgramPart part,
    TrainingSummary training,
    StandardLevel level,
  ) {
    final CardioMode? mode = part.cardioMode;
    if (mode == null) {
      return training.kind == part.kindFor(level);
    }
    if (training.kind == TrainingKind.lightCardio) {
      return mode == CardioMode.zone2;
    }
    return training.kind == TrainingKind.cardio &&
        training.cardioMode == mode.name;
  }

  static Map<DateTime, List<TrainingSummary>> _byDate(
    Iterable<TrainingSummary> trainings,
  ) {
    final Map<DateTime, List<TrainingSummary>> days =
        <DateTime, List<TrainingSummary>>{};
    for (final TrainingSummary training in trainings) {
      final DateTime at = training.startedAt.toLocal();
      days
          .putIfAbsent(
            DateTime(at.year, at.month, at.day),
            () => <TrainingSummary>[],
          )
          .add(training);
    }
    return days;
  }
}
