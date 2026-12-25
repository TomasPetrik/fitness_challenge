import 'dart:async';
import 'dart:math' as math;

import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_choice_field.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_period_fields.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_reset_heading.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

typedef ProgramInputsEdit =
    void Function(ProgramInputs Function(ProgramInputs current) change);

/// Heading, 1, 2, 3, or 4+ months, and the dates they give. The first day can be
/// changed together with the months. A last day that does not make whole
/// months leaves none of them selected.
class PreparationLengthFields extends StatelessWidget {
  const PreparationLengthFields({
    required this.inputs,
    required this.today,
    required this.onEdit,
    super.key,
  });

  final ProgramInputs inputs;
  final DateTime today;
  final ProgramInputsEdit onEdit;

  Future<void> _pickStart(BuildContext context, ProgramPeriod period) async {
    final DateTime? start = await pickProgramStart(
      context,
      today: today,
      period: period,
      end: inputs.endDate,
    );
    if (start != null) {
      onEdit(
        (ProgramInputs current) => current.withStart(start, from: period.start),
      );
    }
  }

  Future<void> _pickEnd(BuildContext context, ProgramPeriod period) async {
    final DateTime? end = await pickProgramEnd(context, period: period);
    if (end != null) {
      onEdit(
        (ProgramInputs current) => current.withEnd(end, from: period.start),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ProgramPeriod period = inputs.periodFrom(inputs.startFrom(today));
    final int? months = period.wholeMonths;
    final PreparationLength? length = months == null
        ? null
        : PreparationLength.values[math.min(
                months,
                PreparationLength.values.length,
              ) -
              1];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: <Widget>[
        ProgramResetHeading(
          title: Text(
            l10n.programLength,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          onReset: inputs.hasDefaultPeriod(today)
              ? null
              : () => onEdit(
                  (ProgramInputs current) => current.withDefaultPeriod(),
                ),
        ),
        SegmentedButton<PreparationLength>(
          showSelectedIcon: false,
          emptySelectionAllowed: true,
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
          selected: <PreparationLength>{?length},
          onSelectionChanged: (Set<PreparationLength> selected) {
            // Empty after a tap on the selected one.
            if (selected.firstOrNull case final PreparationLength next) {
              onEdit(
                (ProgramInputs current) => current.withMonths(
                  next == PreparationLength.fourMonthsOrMore
                      ? current.longPreparationMonths
                      : next.index + 1,
                ),
              );
            }
          },
        ),
        if (length == PreparationLength.fourMonthsOrMore)
          ProgramChoiceField<int>(
            label: l10n.programTotalMonths,
            value: months!,
            options: <int, String>{
              for (
                var months = ProgramInputs.minimumLongMonths;
                months <= ProgramInputs.maximumLongMonths;
                months++
              )
                months: '$months',
            },
            onChanged: (int months) =>
                onEdit((ProgramInputs current) => current.withMonths(months)),
          ),
        ProgramPeriodFields(
          period: period,
          isCompetition: inputs.endsWithCompetition,
          onChangeStart: () => unawaited(_pickStart(context, period)),
          onChangeEnd: () => unawaited(_pickEnd(context, period)),
          onCompetition: (bool isCompetition) => onEdit(
            (ProgramInputs current) =>
                current.copyWith(endsWithCompetition: isCompetition),
          ),
        ),
      ],
    );
  }
}
