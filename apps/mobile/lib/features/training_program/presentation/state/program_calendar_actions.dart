import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current time. Tests replace it to stand on a chosen day of the plan.
final programClockProvider = Provider<DateTime Function()>((Ref ref) {
  return DateTime.now;
});

/// Numbers of the plan being followed, as they are in the week shown.
final programCalendarScheduleProvider = Provider<ProgramSchedule?>((Ref ref) {
  final ProgramProgress? progress = ref.watch(programProgressProvider);
  return progress?.calendar.scheduleOf(progress.shownWeek);
});

/// The plan compared with the history. Null without a plan, or until both are
/// read.
final programProgressProvider = Provider<ProgramProgress?>((Ref ref) {
  final ProgramCalendar? calendar = ref.watch(programCalendarProvider).value;
  final List<TrainingSummary>? trainings = ref
      .watch(trainingHistorySummariesProvider)
      .value;
  if (calendar == null || trainings == null) {
    return null;
  }
  return ProgramProgress(
    calendar: calendar,
    trainings: trainings,
    now: ref.watch(programClockProvider)(),
  );
});

final programCalendarActionsProvider = Provider<ProgramCalendarActions>((
  Ref ref,
) {
  return ProgramCalendarActions(ref);
});

/// Changes of the plan being followed.
final class ProgramCalendarActions {
  ProgramCalendarActions(this._ref);

  final Ref _ref;

  TrainingPlanSync get _sync => _ref.read(trainingPlanSyncProvider);
  DateTime get _now => _ref.read(programClockProvider)();

  /// Starts [calendar] instead of the current plan. The trainings are set to
  /// its first week right away, also when it starts later.
  Future<void> start(ProgramCalendar calendar) {
    return _install((_) => calendar, restartsWeek: true);
  }

  /// Saves a changed placement of days and sets the trainings of today.
  Future<void> change(
    ProgramCalendar Function(ProgramCalendar current) change,
  ) {
    return _install(
      (ProgramCalendar? current) => current == null ? null : change(current),
      restartsWeek: false,
    );
  }

  /// The trainings keep their setups and the history stays.
  Future<void> end() {
    return _sync.install((TrainingPlans current) {
      return TrainingPlans(calendar: current.calendar?.ended());
    });
  }

  /// Writes the setups of today into the trainings, once a day.
  Future<void> applyToday() async {
    final ProgramCalendar? calendar = await _ref
        .read(programCalendarStoreProvider)
        .load();
    if (calendar == null || _todayPlans(calendar, null) == null) {
      return;
    }
    await _sync.installHere((TrainingPlans current) {
      final ProgramCalendar? latest = current.calendar;
      return latest == null
          ? const TrainingPlans()
          : _todayPlans(latest, current) ?? const TrainingPlans();
    });
  }

  /// Opens the cardio screen on the type of [part]. Other trainings have one
  /// type only.
  Future<void> prepare(ProgramPart part) async {
    await applyToday();
    final CardioMode? mode = part.cardioMode;
    if (mode == null) {
      return;
    }
    await _sync.installHere(
      (TrainingPlans current) => TrainingPlans(
        cardio: (current.cardio ?? CardioSetup.standard()).copyWith(mode: mode),
      ),
    );
  }

  Future<void> _install(
    ProgramCalendar? Function(ProgramCalendar? current) change, {
    required bool restartsWeek,
  }) {
    return _sync.install((TrainingPlans current) {
      final ProgramCalendar? after = change(current.calendar);
      if (after == null) {
        return const TrainingPlans();
      }
      return _todayPlans(after, current, restartsWeek: restartsWeek) ??
          TrainingPlans(calendar: after);
    });
  }

  /// Null when today is already set, or when its phase has no training days.
  TrainingPlans? _todayPlans(
    ProgramCalendar calendar,
    TrainingPlans? current, {
    bool restartsWeek = false,
  }) {
    final DateTime now = _now;
    final int week = calendar.weekAt(now).clamp(1, calendar.weekCount);
    final bool isOutside = calendar.weekAt(now) != week;
    final int position = isOutside ? 0 : calendar.positionAt(now);
    final ProgramDayKey today = (
      week: week,
      day: calendar.layoutOf(week).order[position],
    );
    if (calendar.isEnded ||
        calendar.isOver(now) ||
        calendar.confirmedLayoutOf(week) == null ||
        calendar.applied == today && !restartsWeek) {
      return null;
    }
    final TrainingPlans plans = programDayPlans(
      schedule: calendar.scheduleOf(week),
      level: calendar.inputs.level,
      week: week,
      parts: calendar.partsOf(week, position),
      isNewWeek: restartsWeek || calendar.applied?.week != week,
      current: current ?? const TrainingPlans(),
      now: now,
    );
    return TrainingPlans(
      strength: plans.strength,
      emom: plans.emom,
      cardio: plans.cardio,
      speedFit: plans.speedFit,
      intervals: plans.intervals,
      calendar: calendar.withApplied(today),
    );
  }
}
