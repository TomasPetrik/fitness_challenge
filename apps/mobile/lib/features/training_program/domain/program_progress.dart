import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_competition.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';

/// A past day is [done] when at least half of its parts was trained, [partial]
/// when fewer were, and [missed] when none was. The day of today stays
/// [planned] until all of it is trained.
enum ProgramDayStatus { rest, planned, missed, partial, done }

/// A part of a day and whether it was trained. One attempt of Speed Fit is
/// enough.
final class ProgramPartProgress {
  const ProgramPartProgress({required this.part, required this.isDone});

  final ProgramPart part;
  final bool isDone;
}

final class ProgramDayProgress {
  const ProgramDayProgress({
    required this.week,
    required this.position,
    required this.date,
    required this.parts,
    required this.isPast,
    this.daysToCompetition,
  });

  final int week;
  final int position;
  final DateTime date;
  final List<ProgramPartProgress> parts;
  final bool isPast;

  /// Null in a plan without a competition.
  final int? daysToCompetition;

  bool get isCompetition => daysToCompetition == 0;

  bool get _isFixed =>
      daysToCompetition != null && isFixedBeforeCompetition(daysToCompetition!);

  int get doneParts =>
      parts.where((ProgramPartProgress part) => part.isDone).length;

  bool get isStarted => doneParts > 0;
  bool get isComplete => parts.isNotEmpty && doneParts == parts.length;

  /// Half of the parts is enough for the day to count as done, today as well.
  bool get countsAsDone => parts.isNotEmpty && doneParts * 2 >= parts.length;

  ProgramDayStatus get status {
    if (parts.isEmpty) {
      return ProgramDayStatus.rest;
    }
    if (isPast ? countsAsDone : isComplete) {
      return ProgramDayStatus.done;
    }
    if (!isPast) {
      return ProgramDayStatus.planned;
    }
    return isStarted ? ProgramDayStatus.partial : ProgramDayStatus.missed;
  }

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
        ProgramPartProgress(part: part, isDone: _isDone(part, date)),
    ];
    return ProgramDayProgress(
      week: week,
      position: position,
      date: date,
      daysToCompetition: calendar.daysToCompetition(week, position),
      parts: parts,
      isPast: date.isBefore(today),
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
        if (day.countsAsDone) {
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

  /// The part of today that a training started at [startedAt] finished, and
  /// the one that follows, if any is left. Null when the training is not in
  /// the plan of today.
  ({ProgramPart finished, ProgramPart? next})? continuationAfter({
    required TrainingKind kind,
    required String? cardioMode,
    required DateTime startedAt,
  }) {
    if (!hasStarted ||
        isFinished ||
        needsTrainingDays ||
        _dateOf(startedAt) != today) {
      return null;
    }
    final ProgramDayProgress day = this.day(
      currentWeek,
      calendar.positionAt(today),
    );
    for (final ProgramPartProgress progress in day.parts) {
      if (progress.isDone && _matches(progress.part, kind, cardioMode)) {
        return (finished: progress.part, next: day.nextPart);
      }
    }
    return null;
  }

  bool _isDone(ProgramPart part, DateTime date) {
    return (_trainings[date] ?? const <TrainingSummary>[]).any(
      (TrainingSummary training) =>
          _matches(part, training.kind, training.cardioMode),
    );
  }

  bool _matches(ProgramPart part, TrainingKind kind, String? cardioMode) {
    final CardioMode? mode = part.cardioMode;
    if (mode == null) {
      return kind == part.kindFor(calendar.inputs.level);
    }
    if (kind == TrainingKind.lightCardio) {
      return mode == CardioMode.zone2;
    }
    return kind == TrainingKind.cardio && cardioMode == mode.name;
  }

  static DateTime _dateOf(DateTime time) {
    final DateTime local = time.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static Map<DateTime, List<TrainingSummary>> _byDate(
    Iterable<TrainingSummary> trainings,
  ) {
    final Map<DateTime, List<TrainingSummary>> days =
        <DateTime, List<TrainingSummary>>{};
    for (final TrainingSummary training in trainings) {
      days
          .putIfAbsent(_dateOf(training.startedAt), () => <TrainingSummary>[])
          .add(training);
    }
    return days;
  }
}
