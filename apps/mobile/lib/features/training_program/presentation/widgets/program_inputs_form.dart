import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/preparation_length_fields.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_choice_field.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_number_field.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Results of the entry tests, the length, and the discipline.
class ProgramInputsForm extends StatelessWidget {
  const ProgramInputsForm({
    required this.inputs,
    required this.schedule,
    required this.today,
    required this.onEdit,
    super.key,
  });

  /// Fields in the order of the plan.
  static const List<ProgramExercise> _enduranceFields = <ProgramExercise>[
    ProgramExercise.pullUp,
    ProgramExercise.dip,
    ProgramExercise.burpee,
    ProgramExercise.squat,
    ProgramExercise.legRaise,
    ProgramExercise.lunge,
  ];

  final ProgramInputs inputs;
  final ProgramSchedule schedule;

  final DateTime today;
  final ProgramInputsEdit onEdit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: <Widget>[
        _Section(
          children: <Widget>[
            PreparationLengthFields(
              inputs: inputs,
              today: today,
              onEdit: onEdit,
            ),
            ProgramChoiceField<StandardLevel>(
              label: l10n.programDiscipline,
              value: inputs.level,
              options: <StandardLevel, String>{
                StandardLevel.gold: l10n.standardGold,
                StandardLevel.silver: l10n.standardSilver,
                StandardLevel.bronze: l10n.standardBronze,
              },
              onChanged: (StandardLevel level) => onEdit(
                (ProgramInputs current) => current.copyWith(level: level),
              ),
            ),
            _FieldRow(
              wide: ProgramChoiceField<Sex>(
                label: l10n.onboardingSex,
                value: inputs.sex,
                options: <Sex, String>{
                  Sex.male: l10n.onboardingMale,
                  Sex.female: l10n.onboardingFemale,
                },
                onChanged: (Sex sex) => onEdit(
                  (ProgramInputs current) => current.copyWith(sex: sex),
                ),
              ),
              narrow: ProgramNumberField.decimal(
                label: l10n.onboardingWeight('kg'),
                value: inputs.bodyWeightKg,
                emptyValue: ProgramInputs.defaultBodyWeightKg,
                onChanged: (num weight) => onEdit(
                  (ProgramInputs current) =>
                      current.copyWith(bodyWeightKg: weight.toDouble()),
                ),
              ),
            ),
          ],
        ),
        _Section(
          title: l10n.programMaxStrength,
          children: <Widget>[
            ProgramChoiceField<MaxEntryMode>(
              label: l10n.programMaxMode,
              value: inputs.maxEntryMode,
              options: <MaxEntryMode, String>{
                MaxEntryMode.oneRepMax: l10n.programMaxModeOneRepMax,
                MaxEntryMode.repetitionTest: l10n.programMaxModeTest,
              },
              onChanged: (MaxEntryMode mode) => onEdit(
                (ProgramInputs current) => current.copyWith(maxEntryMode: mode),
              ),
            ),
            for (final StrengthLift lift in schedule.lifts)
              _LiftFields(
                key: ValueKey<StrengthLift>(lift),
                lift: lift,
                inputs: inputs,
                estimatedOneRepMaxKg: schedule.estimatedOneRepMaxKg[lift],
                onEdit: onEdit,
              ),
          ],
        ),
        _Section(
          title: l10n.programEnduranceTests,
          note: l10n.programEnduranceTestsNote,
          children: <Widget>[
            for (final ProgramExercise exercise in _enduranceFields)
              _EnduranceTestField(
                key: ValueKey<ProgramExercise>(exercise),
                exercise: exercise,
                inputs: inputs,
                onEdit: onEdit,
              ),
          ],
        ),
      ],
    );
  }
}

/// Card with one group of inputs.
class _Section extends StatelessWidget {
  const _Section({required this.children, this.title, this.note});

  /// Null when the first of [children] has the heading.
  final String? title;
  final String? note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String? title = this.title;
    final String? note = this.note;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: <Widget>[
            if (title != null) Text(title, style: text.titleMedium),
            if (note != null) Text(note, style: text.bodySmall),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Two fields that belong together, side by side.
class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.wide, required this.narrow});

  final Widget wide;
  final Widget narrow;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: <Widget>[
        Expanded(flex: 4, child: wide),
        Expanded(flex: 3, child: narrow),
      ],
    );
  }
}

class _LiftFields extends StatelessWidget {
  const _LiftFields({
    required this.lift,
    required this.inputs,
    required this.estimatedOneRepMaxKg,
    required this.onEdit,
    super.key,
  });

  final StrengthLift lift;
  final ProgramInputs inputs;
  final double? estimatedOneRepMaxKg;
  final ProgramInputsEdit onEdit;

  void _edit(LiftResult Function(LiftResult current) change) {
    onEdit(
      (ProgramInputs current) =>
          current.withLift(lift, change(current.lift(lift))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final LiftResult result = inputs.lift(lift);
    final double? estimated = estimatedOneRepMaxKg;
    final Widget load = ProgramNumberField.decimal(
      label: switch (lift) {
        StrengthLift.pullUp => l10n.programLiftPullUp,
        StrengthLift.dip => l10n.programLiftDip,
        StrengthLift.deadlift => l10n.programLiftDeadlift,
        StrengthLift.squat => l10n.programLiftSquat,
      },
      value: result.loadKg,
      emptyValue: 0,
      helperText: estimated == null
          ? null
          : l10n.programEstimatedOneRepMax(
              programWeight(l10n.localeName, estimated),
            ),
      onChanged: (num load) => _edit(
        (LiftResult current) => current.copyWith(loadKg: load.toDouble()),
      ),
    );
    if (inputs.maxEntryMode == MaxEntryMode.oneRepMax) {
      return load;
    }
    return _FieldRow(
      wide: load,
      narrow: ProgramNumberField.integer(
        label: l10n.programTestRepetitions,
        value: result.repetitions,
        emptyValue: LiftResult.defaultRepetitions,
        helperText: l10n.programFieldRange(1, LiftResult.maximumRepetitions),
        onChanged: (num repetitions) => _edit(
          (LiftResult current) =>
              current.copyWith(repetitions: repetitions.toInt()),
        ),
      ),
    );
  }
}

class _EnduranceTestField extends StatelessWidget {
  const _EnduranceTestField({
    required this.exercise,
    required this.inputs,
    required this.onEdit,
    super.key,
  });

  final ProgramExercise exercise;
  final ProgramInputs inputs;
  final ProgramInputsEdit onEdit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool isByFeel =
        exercise == ProgramExercise.burpee &&
        inputs.level != StandardLevel.gold;
    final String protocol = switch (exercise) {
      ProgramExercise.pullUp => l10n.programTestOneSet,
      ProgramExercise.dip => l10n.programTestOneSetMinute,
      _ => l10n.programTestOneMinute,
    };
    final Widget test = ProgramNumberField.integer(
      label: standardMoveTitle(l10n, exercise.moveFor(inputs.level)),
      value: inputs.testResult(exercise),
      emptyValue: exercise.exampleTestResult,
      helperText: isByFeel ? l10n.programByFeelHint : protocol,
      onChanged: (num repetitions) => onEdit(
        (ProgramInputs current) =>
            current.withTestResult(exercise, repetitions.toInt()),
      ),
    );
    if (isByFeel) {
      return test;
    }
    return _FieldRow(
      wide: test,
      narrow: ProgramNumberField.calculated(
        label: l10n.programEmomStart,
        value: inputs.startRepetitions(exercise),
        emptyValue: 0,
        helperText: _formula(l10n),
        onChanged: (num repetitions) => onEdit(
          (ProgramInputs current) =>
              current.withVerifiedStart(exercise, repetitions.toInt()),
        ),
        onRestore: inputs.isStartOverwritten(exercise)
            ? () => onEdit(
                (ProgramInputs current) =>
                    current.withVerifiedStart(exercise, null),
              )
            : null,
      ),
    );
  }

  /// "30 ÷ 3", with the result when the athlete overwrote it.
  String _formula(AppLocalizations l10n) {
    final int test = inputs.testResult(exercise);
    final int divisor = exercise.testDivisor;
    final int calculated = inputs.calculatedStart(exercise);
    final String division = test ~/ divisor > calculated
        ? l10n.programEmomFormulaCapped(test, divisor, calculated)
        : '$test ÷ $divisor';
    return inputs.isStartOverwritten(exercise)
        ? '$division → $calculated'
        : division;
  }
}
