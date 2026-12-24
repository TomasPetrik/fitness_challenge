import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_choice_field.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

typedef ProgramInputsEdit =
    void Function(ProgramInputs Function(ProgramInputs current) change);

/// 1, 2, 3, or 4+ months, and the exact number of months for a longer one.
class PreparationLengthFields extends StatelessWidget {
  const PreparationLengthFields({
    required this.inputs,
    required this.onEdit,
    super.key,
  });

  final ProgramInputs inputs;
  final ProgramInputsEdit onEdit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: <Widget>[
        SegmentedButton<PreparationLength>(
          showSelectedIcon: false,
          segments: <ButtonSegment<PreparationLength>>[
            for (final PreparationLength length in PreparationLength.values)
              ButtonSegment<PreparationLength>(
                value: length,
                label: Text(
                  length == PreparationLength.fourMonthsOrMore
                      ? l10n.programLengthLong
                      : '${length.index + 1}',
                ),
              ),
          ],
          selected: <PreparationLength>{inputs.length},
          onSelectionChanged: (Set<PreparationLength> selected) => onEdit(
            (ProgramInputs current) => current.copyWith(length: selected.first),
          ),
        ),
        if (inputs.hasStrengthPhase)
          ProgramChoiceField<int>(
            label: l10n.programTotalMonths,
            value: inputs.longPreparationMonths,
            options: <int, String>{
              for (
                var months = ProgramInputs.minimumLongMonths;
                months <= ProgramInputs.maximumLongMonths;
                months++
              )
                months: '$months',
            },
            onChanged: (int months) => onEdit(
              (ProgramInputs current) =>
                  current.copyWith(longPreparationMonths: months),
            ),
          ),
      ],
    );
  }
}
