import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lines derived from local history and the running program. Recomputes only
/// when one of them, the EMOM plan, or the body weight changes.
final trainingProgressProvider = Provider<TrainingProgress>((Ref ref) {
  final List<SavedTraining>? trainings = ref
      .watch(trainingHistoryProvider)
      .value;
  if (trainings == null) {
    return const TrainingProgress(sections: <ProgressSection>[]);
  }
  final EmomPlan? plan = ref.watch(lastEmomPlanProvider).asData?.value;
  final ProgramCalendar? calendar = ref.watch(programCalendarProvider).value;
  final int? weightKg = ref.watch(
    athleteProfileProvider.select(
      (AthleteProfileState state) => switch (state) {
        AthleteProfileReady(:final profile) => profile.weightKg,
        _ => null,
      },
    ),
  );
  return trainingProgress(
    trainings,
    emomMoveNames: <String>[
      if (plan != null)
        for (final EmomSlot slot in plan.slots) slot.move.name,
    ],
    targets: calendar == null || calendar.isEnded
        ? null
        : ProgramTargets(calendar),
    bodyWeightKg: weightKg?.toDouble(),
    now: ref.watch(programClockProvider)(),
  );
});
