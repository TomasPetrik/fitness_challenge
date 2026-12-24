import 'dart:async';

import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calculator_controller.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/preparation_length_fields.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Copies one week of the calculated plan into the setups of the trainings.
///
/// Setting the plan starts it from week 1. Once a week has passed, the next
/// one can be set without starting again.
class SetProgramWeek extends ConsumerWidget {
  const SetProgramWeek({
    required this.inputs,
    required this.schedule,
    super.key,
  });

  final ProgramInputs inputs;
  final ProgramSchedule schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final StrengthProgramLoads? last = ref
        .watch(lastStrengthPlanProvider)
        .value
        ?.program;
    final int weekCount = schedule.strengthWeeks.length;
    final int week = suggestedProgramWeek(
      last: last,
      weekCount: weekCount,
      now: DateTime.now(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: <Widget>[
        FilledButton(
          onPressed: () => unawaited(_startPlan(context, ref)),
          child: Text(l10n.programSetPlan),
        ),
        if (last != null) ...<Widget>[
          if (week > last.week)
            OutlinedButton(
              onPressed: () => unawaited(
                _setWeek(ref.read(trainingPlanSyncProvider), inputs, week),
              ),
              child: Text(l10n.programSetNextWeek(week, weekCount)),
            ),
          Text(
            l10n.programSetWeekDone(
              last.week,
              MaterialLocalizations.of(context).formatShortDate(last.setAt),
            ),
            textAlign: TextAlign.center,
          ),
          if (week == last.week && week < weekCount)
            Text(
              l10n.programSetNextHint,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
        ],
      ],
    );
  }

  Future<void> _startPlan(BuildContext context, WidgetRef ref) async {
    final TrainingPlanSync sync = ref.read(trainingPlanSyncProvider);
    final ProgramInputsController form = ref.read(
      programInputsProvider.notifier,
    );
    final TrainingHistoryRepository history = ref.read(
      trainingHistoryRepositoryProvider,
    );
    final StrengthPlan? saved = await ref.read(lastStrengthPlanProvider.future);
    final bool endsPrevious = await _hasTrained(saved?.program, history);
    if (!context.mounted) {
      return;
    }
    final ProgramInputs? chosen = await showDialog<ProgramInputs>(
      context: context,
      builder: (BuildContext context) =>
          _SetPlanDialog(inputs: inputs, endsPrevious: endsPrevious),
    );
    if (chosen == null) {
      return;
    }
    // The tables below the button show the plan that was set.
    form.edit(
      (ProgramInputs current) => current.copyWith(
        length: chosen.length,
        longPreparationMonths: chosen.longPreparationMonths,
      ),
    );
    await _setWeek(sync, chosen, 1);
  }

  /// At least one training was done since the plan of [last] started.
  Future<bool> _hasTrained(
    StrengthProgramLoads? last,
    TrainingHistoryRepository history,
  ) async {
    if (last == null) {
      return false;
    }
    final DateTime start = programStartedAt(last);
    final List<TrainingSummary> trainings = await history
        .watchSummaries()
        .first;
    return trainings.any(
      (TrainingSummary training) => !training.startedAt.isBefore(start),
    );
  }

  Future<void> _setWeek(TrainingPlanSync sync, ProgramInputs inputs, int week) {
    return sync.install(
      (TrainingPlans current) => programWeekPlans(
        schedule: calculateProgram(inputs),
        level: inputs.level,
        week: week,
        current: current,
        now: DateTime.now(),
      ),
    );
  }
}

/// Asks for the length of the preparation. Returns the inputs with it.
class _SetPlanDialog extends StatefulWidget {
  const _SetPlanDialog({required this.inputs, required this.endsPrevious});

  final ProgramInputs inputs;
  final bool endsPrevious;

  @override
  State<_SetPlanDialog> createState() => _SetPlanDialogState();
}

class _SetPlanDialogState extends State<_SetPlanDialog> {
  late ProgramInputs _inputs = widget.inputs;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ThemeData theme = Theme.of(context);
    return AlertDialog(
      title: Text(l10n.programSetPlan),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: <Widget>[
              Text(l10n.programLength),
              PreparationLengthFields(
                inputs: _inputs,
                onEdit: (ProgramInputs Function(ProgramInputs) change) =>
                    setState(() => _inputs = change(_inputs)),
              ),
              if (widget.endsPrevious)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: <Widget>[
                    Icon(
                      Icons.warning_amber_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    Expanded(child: Text(l10n.programSetEndsPrevious)),
                  ],
                ),
              Text(
                _inputs.hasStrengthPhase
                    ? l10n.programSetStrengthOnly
                    : l10n.programSetOverwrites,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_inputs),
          child: Text(l10n.programSetConfirm),
        ),
      ],
    );
  }
}
