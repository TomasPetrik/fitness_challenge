import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/emom_output_chart.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_reps_form.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_weights_form.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Returns true after the athlete saved weights or repetitions.
Future<bool> showTrainingWorkDialog(
  BuildContext context, {
  required TrainingKind kind,
  required TrainingSessionFinished finished,
  required StrengthPlan? strengthPlan,
  required EmomPlan? emomPlan,
  required WidgetRef ref,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return _TrainingWorkDialog(
        kind: kind,
        finished: finished,
        strengthPlan: strengthPlan,
        emomPlan: emomPlan,
        ref: ref,
      );
    },
  ).then((bool? saved) => saved ?? false);
}

class _TrainingWorkDialog extends StatelessWidget {
  const _TrainingWorkDialog({
    required this.kind,
    required this.finished,
    required this.strengthPlan,
    required this.emomPlan,
    required this.ref,
  });

  final TrainingKind kind;
  final TrainingSessionFinished finished;
  final StrengthPlan? strengthPlan;
  final EmomPlan? emomPlan;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.72;
    final Widget? form = _form(context, l10n);
    if (form == null) {
      return AlertDialog(
        title: Text(l10n.repetitions),
        content: Text(l10n.historyLoadFailed),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.continueLabel),
          ),
        ],
      );
    }
    final String title = kind == TrainingKind.strength
        ? l10n.weightsTitle
        : l10n.repetitions;
    final String intro = kind == TrainingKind.strength
        ? l10n.weightsHint
        : standardLevelOf(kind) != null
        ? l10n.stationRepsHint
        : l10n.repetitionsHint;
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(intro),
                const SizedBox(height: 16),
                form,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _form(BuildContext context, AppLocalizations l10n) {
    if (kind == TrainingKind.strength) {
      final StrengthPlan? plan = strengthPlan;
      if (plan == null) {
        return null;
      }
      return ExerciseWeightsForm(
        showHeader: false,
        labels: <String>[
          for (final move in plan.moves) standardMoveTitle(l10n, move),
        ],
        sets: plan.sets,
        onSave: (List<String> weights, List<List<int?>> setReps) async {
          await ref
              .read(trainingSessionProvider.notifier)
              .saveExerciseWeights(weights, setReps);
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        },
      );
    }
    if (finished.exerciseCount <= 0) {
      return null;
    }
    if (standardLevelOf(kind) != null) {
      final training = finished.toSaved();
      return ExerciseRepsForm(
        showHeader: false,
        exerciseCount: finished.exerciseCount,
        labels: <String>[
          for (var index = 0; index < finished.exerciseCount; index++)
            trainingExerciseTitle(l10n, training, index),
        ],
        onSave: (List<List<int?>> stations) async {
          await ref
              .read(trainingSessionProvider.notifier)
              .saveStationReps(<int?>[
                for (final List<int?> station in stations) station.first,
              ]);
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        },
      );
    }
    return ExerciseRepsForm(
      showHeader: false,
      exerciseCount: finished.exerciseCount,
      rounds: finished.emomCounts,
      labels: <String>[
        for (var index = 0; index < finished.exerciseCount; index++)
          emomPlan != null && index < emomPlan!.slots.length
              ? standardMoveTitle(l10n, emomPlan!.slots[index].move)
              : '',
      ],
      initialReps: finished.exerciseReps,
      initialSetReps: finished.exerciseSetReps,
      onSave: (List<List<int?>> minutes) async {
        await ref
            .read(trainingSessionProvider.notifier)
            .saveExerciseReps(minutes);
        if (context.mounted) {
          Navigator.pop(context, true);
        }
      },
    );
  }
}
