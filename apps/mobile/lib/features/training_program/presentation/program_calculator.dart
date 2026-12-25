import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calculator_controller.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_inputs_form.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_tables.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/set_program_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// First page of the PROFESIONÁL plan: test results in, training tables out.
///
/// The plan reader around it does the scrolling.
class ProgramCalculator extends ConsumerWidget {
  const ProgramCalculator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ProgramInputs? inputs = ref.watch(programInputsProvider).value;
    final ProgramSchedule? schedule = ref.watch(programScheduleProvider);
    if (inputs == null || schedule == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: <Widget>[
        Text(l10n.programCalculatorIntro),
        ProgramInputsForm(
          inputs: inputs,
          schedule: schedule,
          today: DateUtils.dateOnly(ref.watch(programClockProvider)()),
          onEdit: ref.read(programInputsProvider.notifier).edit,
        ),
        if (schedule.strengthPhaseWeeks > 0)
          Text(
            l10n.programPhaseNote(
              schedule.strengthWeeks.length,
              schedule.strengthPhaseWeeks,
            ),
          ),
        SetProgramPlan(inputs: inputs),
        Text(l10n.programTablesNote),
        ProgramTables(schedule: schedule, level: inputs.level),
      ],
    );
  }
}
