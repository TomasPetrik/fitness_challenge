import 'dart:async';

import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/presentation/pages/program_days_page.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calculator_controller.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/preparation_length_fields.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Starts the calculated plan: its length, then the training days, and then
/// Home with the first week.
class SetProgramPlan extends ConsumerWidget {
  const SetProgramPlan({required this.inputs, super.key});

  final ProgramInputs inputs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ProgramCalendar? calendar = ref.watch(programCalendarProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: <Widget>[
        FilledButton(
          onPressed: () => unawaited(_setPlan(context, ref)),
          child: Text(l10n.programSetPlan.toUpperCase()),
        ),
        if (calendar != null)
          Text(
            l10n.programActive(programDate(context, calendar.startDate)),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }

  Future<void> _setPlan(BuildContext context, WidgetRef ref) async {
    final ProgramInputsController form = ref.read(
      programInputsProvider.notifier,
    );
    final ProgramCalendarActions actions = ref.read(
      programCalendarActionsProvider,
    );
    final DateTime now = ref.read(programClockProvider)();
    final DateTime today = DateUtils.dateOnly(now);
    final bool endsPrevious = await _hasTrained(ref);
    if (!context.mounted) {
      return;
    }
    final ProgramInputs? chosen = await showDialog<ProgramInputs>(
      context: context,
      builder: (BuildContext context) => _SetPlanDialog(
        inputs: inputs,
        today: today,
        endsPrevious: endsPrevious,
      ),
    );
    if (chosen == null || !context.mounted) {
      return;
    }
    final ProgramCalendar? calendar = await showProgramDays(
      context,
      calendar: ProgramCalendar(
        productId: kProfessionalProgramId,
        startDate: chosen.startFrom(today),
        inputs: chosen,
      ),
      week: 1,
      reason: ProgramDaysReason.newPlan,
      now: now,
    );
    if (calendar == null) {
      return;
    }
    // The tables below the button show the plan that was set.
    form.edit((_) => calendar.inputs);
    await actions.start(calendar);
    if (context.mounted) {
      context.go('/');
    }
  }

  /// At least one training was done since the current plan started.
  Future<bool> _hasTrained(WidgetRef ref) async {
    final ProgramCalendar? current = ref.read(programCalendarProvider).value;
    if (current == null) {
      return false;
    }
    final List<TrainingSummary> trainings = await ref
        .read(trainingHistoryRepositoryProvider)
        .watchSummaries()
        .first;
    return trainings.any(
      (TrainingSummary training) =>
          !training.startedAt.isBefore(current.startDate),
    );
  }
}

/// Asks for the length of the preparation. Returns the inputs with it.
class _SetPlanDialog extends StatefulWidget {
  const _SetPlanDialog({
    required this.inputs,
    required this.today,
    required this.endsPrevious,
  });

  final ProgramInputs inputs;
  final DateTime today;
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
    final ProgramPeriod period = _inputs.periodFrom(
      _inputs.startFrom(widget.today),
    );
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
              PreparationLengthFields(
                inputs: _inputs,
                today: widget.today,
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
              Text(l10n.programSetNextStep),
              Text(
                period.strengthWeekCount > 0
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
