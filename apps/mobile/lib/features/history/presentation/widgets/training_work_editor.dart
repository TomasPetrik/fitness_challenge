import 'dart:math' as math;

import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/emom_reps.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/emom_output_chart.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_reps_form.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_weights_form.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/third_lift_choice.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repetitions or weights the athlete can still fill in from history.
class TrainingWorkEditor extends ConsumerStatefulWidget {
  const TrainingWorkEditor({required this.training, super.key});

  final SavedTraining training;

  @override
  ConsumerState<TrainingWorkEditor> createState() => _TrainingWorkEditorState();
}

class _TrainingWorkEditorState extends ConsumerState<TrainingWorkEditor> {
  var _editing = false;

  /// Third lift picked in the open editor. Null keeps the stored one.
  StandardMove? _third;

  @override
  void didUpdateWidget(TrainingWorkEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.training.id != widget.training.id) {
      _editing = false;
      _third = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final training = widget.training;
    return switch (training.kind) {
      TrainingKind.emom => _emom(context, training),
      TrainingKind.strength => _strength(context, training),
      TrainingKind.gold ||
      TrainingKind.silver ||
      TrainingKind.bronze => _stations(context, training),
      TrainingKind.speedFit => _speedFit(context, training),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _stations(BuildContext context, SavedTraining training) {
    final int count = _stationCount(training);
    if (count == 0) {
      return const SizedBox.shrink();
    }
    return _singleCounts(
      training,
      hint: context.l10n.stationRepsHint,
      labels: <String>[
        for (var index = 0; index < count; index++)
          trainingExerciseTitle(context.l10n, training, index),
      ],
    );
  }

  Widget _speedFit(BuildContext context, SavedTraining training) {
    return _singleCounts(
      training,
      hint: context.l10n.speedFitRepsHint,
      labels: <String>[context.l10n.speedFitStopReps],
    );
  }

  /// One number for each of [labels].
  Widget _singleCounts(
    SavedTraining training, {
    required List<String> labels,
    required String hint,
  }) {
    if (training.hasExerciseReps && !_editing) {
      return _editButton(context.l10n.historyEditRepetitions);
    }
    return ExerciseRepsForm(
      key: ValueKey<String>(training.id),
      exerciseCount: labels.length,
      hint: hint,
      labels: labels,
      initialReps: training.exerciseReps,
      onSave: (List<List<int?>> counts) async {
        await _persist(
          training.withLoggedWork(
            exerciseReps: <int?>[
              for (final List<int?> count in counts) count.first,
            ],
          ),
        );
        _closeEditor();
      },
    );
  }

  Widget _emom(BuildContext context, SavedTraining training) {
    final plan = ref.watch(lastEmomPlanProvider).asData?.value;
    final count = _emomCount(training, plan);
    if (count == 0) {
      return const SizedBox.shrink();
    }
    if ((training.hasExerciseReps || training.hasExerciseSetReps) &&
        !_editing) {
      return _editButton(context.l10n.historyEditRepetitions);
    }
    return ExerciseRepsForm(
      exerciseCount: count,
      rounds: _emomRounds(training, plan, count),
      labels: _emomLabels(context, training, plan, count),
      initialReps: training.exerciseReps,
      initialSetReps: training.exerciseSetReps,
      onSave: (List<List<int?>> minutes) => _saveReps(training, plan, minutes),
    );
  }

  Widget _strength(BuildContext context, SavedTraining training) {
    final fallback =
        ref.watch(lastStrengthPlanProvider).asData?.value ??
        StrengthPlan.standard();
    final shape = _strengthShape(
      context.l10n,
      training,
      fallback,
      third: _third,
    );
    if (shape.labels.isEmpty) {
      return const SizedBox.shrink();
    }
    final missing =
        !training.hasExerciseWeights && !training.hasExerciseSetReps;
    if (!missing && !_editing) {
      return _editButton(context.l10n.historyEditWeights);
    }
    return ExerciseWeightsForm(
      labels: shape.labels,
      sets: shape.sets,
      initialWeights: training.exerciseWeights,
      initialSetReps: training.exerciseSetReps,
      belowLifts: ThirdLiftChoice(
        selected: StandardMove.values
            .asNameMap()[shape.moves[StrengthPlan.exerciseCount - 1]],
        onSelected: (StandardMove move) => setState(() => _third = move),
      ),
      onSave: (List<String> weights, List<List<int?>> setReps) {
        return _saveWeights(training, shape.moves, weights, setReps);
      },
    );
  }

  Widget _editButton(String label) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        // The label starts where the exercise names above it do.
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () => setState(() => _editing = true),
        child: Text(label),
      ),
    );
  }

  Future<void> _saveReps(
    SavedTraining training,
    EmomPlan? plan,
    List<List<int?>> minutes,
  ) async {
    final int count = minutes.length;
    final List<int> counts = training.hasEmomCounts
        ? training.emomCounts
        : plan != null && plan.counts.length == count
        ? plan.counts
        : training.emomCounts;
    await _persist(
      training.withLoggedWork(
        exerciseReps: sharedEmomReps(minutes),
        exerciseSetReps: minutes,
        exerciseMoves: _emomMoveNames(training, plan, count),
        emomCounts: counts.length == count ? counts : training.emomCounts,
      ),
    );
    _closeEditor();
  }

  Future<void> _saveWeights(
    SavedTraining training,
    List<String> moves,
    List<String> weights,
    List<List<int?>> setReps,
  ) async {
    final named =
        moves.length == weights.length &&
        moves.every((String name) => name.isNotEmpty);
    await _persist(
      training.withLoggedWork(
        exerciseWeights: weights,
        exerciseSetReps: setReps,
        exerciseMoves: named ? moves : training.exerciseMoves,
      ),
    );
    _closeEditor();
  }

  void _closeEditor() {
    if (!mounted) {
      return;
    }
    setState(() {
      _editing = false;
      _third = null;
    });
  }

  Future<void> _persist(SavedTraining training) async {
    await ref
        .read(trainingHistoryRepositoryProvider)
        .save(training, replaceLoggedWork: true);
    ref.invalidate(savedTrainingProvider(training.id));
    ref.invalidate(trainingHistoryProvider);
  }
}

/// Stations the training had: those with a stored count or name, or those the
/// timer went through.
int _stationCount(SavedTraining training) {
  var count = math.max(
    training.exerciseReps.length,
    training.exerciseMoves.length,
  );
  for (final EffortSpan span in training.effortSpans) {
    if (span.isWork) {
      count = math.max(count, span.exercise + 1);
    }
  }
  return math.min(count, AdvancedTimer.maximumRounds);
}

List<int> _emomRounds(SavedTraining training, EmomPlan? plan, int count) {
  final List<int> counts = training.hasEmomCounts
      ? training.emomCounts
      : plan != null && plan.counts.length == count
      ? plan.counts
      : const <int>[];
  return <int>[
    for (var index = 0; index < count; index++)
      _roundCount(training, counts, index),
  ];
}

int _roundCount(SavedTraining training, List<int> counts, int index) {
  if (index < counts.length && counts[index] > 0) {
    return counts[index];
  }
  if (index < training.exerciseSetReps.length &&
      training.exerciseSetReps[index].isNotEmpty) {
    return training.exerciseSetReps[index].length;
  }
  return 1;
}

int _emomCount(SavedTraining training, EmomPlan? plan) {
  var count = training.exerciseReps.length;
  if (training.emomCounts.length > count) {
    count = training.emomCounts.length;
  }
  if (training.exerciseMoves.length > count) {
    count = training.exerciseMoves.length;
  }
  if (count == 0 && plan != null) {
    return plan.slots.length;
  }
  return count;
}

List<String> _emomLabels(
  BuildContext context,
  SavedTraining training,
  EmomPlan? plan,
  int count,
) {
  final names = training.hasExerciseMoves
      ? training.exerciseMoves
      : plan == null
      ? const <String>[]
      : <String>[for (final slot in plan.slots) slot.move.name];
  return <String>[
    for (var index = 0; index < count; index++)
      _moveTitle(context.l10n, index < names.length ? names[index] : null) ??
          context.l10n.exerciseNumber(index + 1),
  ];
}

List<String> _emomMoveNames(SavedTraining training, EmomPlan? plan, int count) {
  if (training.hasExerciseMoves || plan == null || plan.slots.length != count) {
    return training.exerciseMoves;
  }
  return <String>[for (final slot in plan.slots) slot.move.name];
}

class _StrengthShape {
  const _StrengthShape({
    required this.labels,
    required this.sets,
    required this.moves,
  });

  final List<String> labels;
  final int sets;
  final List<String> moves;
}

_StrengthShape _strengthShape(
  AppLocalizations l10n,
  SavedTraining training,
  StrengthPlan fallback, {
  StandardMove? third,
}) {
  final stored = <StandardMove>[];
  for (final name in training.exerciseMoves) {
    final move = StandardMove.values.asNameMap()[name];
    if (move != null) {
      stored.add(move);
    }
  }
  final moves = <StandardMove>[
    ...stored.length >= StrengthPlan.exerciseCount ? stored : fallback.moves,
  ];
  if (third != null) {
    moves[StrengthPlan.exerciseCount - 1] = third;
  }
  var lifts = training.exerciseWeights.length;
  if (training.exerciseSetReps.length > lifts) {
    lifts = training.exerciseSetReps.length;
  }
  if (moves.length > lifts) {
    lifts = moves.length;
  }
  var sets = 0;
  for (final row in training.exerciseSetReps) {
    if (row.length > sets) {
      sets = row.length;
    }
  }
  if (sets == 0) {
    sets = fallback.sets;
  }
  return _StrengthShape(
    labels: <String>[
      for (var index = 0; index < lifts; index++)
        index < moves.length
            ? standardMoveTitle(l10n, moves[index])
            : l10n.exerciseNumber(index + 1),
    ],
    sets: sets,
    moves: <String>[
      for (var index = 0; index < lifts; index++)
        index < moves.length ? moves[index].name : '',
    ],
  );
}

String? _moveTitle(AppLocalizations l10n, String? name) {
  if (name == null) {
    return null;
  }
  final move = StandardMove.values.asNameMap()[name];
  if (move == null) {
    return null;
  }
  return standardMoveTitle(l10n, move);
}
