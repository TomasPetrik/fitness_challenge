import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chart groups derived from local history. Recomputes only when history or EMOM plan changes.
final trainingProgressProvider = Provider<TrainingProgress>((Ref ref) {
  final List<SavedTraining>? trainings = ref
      .watch(trainingHistoryProvider)
      .value;
  if (trainings == null) {
    return const TrainingProgress(counted: 0, groups: <ProgressGroup>[]);
  }
  final EmomPlan? plan = ref.watch(lastEmomPlanProvider).asData?.value;
  final List<String> emomMoveNames = plan == null
      ? const <String>[]
      : <String>[for (final EmomSlot slot in plan.slots) slot.move.name];
  return trainingProgress(trainings, emomMoveNames: emomMoveNames);
});