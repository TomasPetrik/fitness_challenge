import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_table.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Every training of the calculated plan, week by week.
class ProgramTables extends StatelessWidget {
  const ProgramTables({required this.schedule, required this.level, super.key});

  final ProgramSchedule schedule;
  final StandardLevel level;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<ComplexWeek> weeks = schedule.complexWeeks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: <Widget>[
        _StrengthTable(schedule: schedule),
        _EmomTable(weeks: weeks, level: level),
        _EmomLoadsTable(loads: schedule.goldLoads, level: level),
        _SimulationTable(weeks: weeks, level: level),
        ProgramTable(
          title: l10n.programSpeedFitTitle,
          note: l10n.programSpeedFitNote,
          columns: <String>[
            l10n.programWeek,
            for (var attempt = 1; attempt <= 3; attempt++)
              l10n.programSpeedFitAttempt(attempt),
          ],
          rows: <List<String>>[
            for (final ComplexWeek week in weeks)
              <String>[
                '${week.week}',
                for (final int repetitions in week.speedFitRepetitions)
                  '$repetitions',
              ],
          ],
        ),
        _IntervalTable(
          title: l10n.programSprintTitle,
          note: l10n.programSprintNote,
          blocks: <IntervalBlock>[
            for (final ComplexWeek week in weeks) week.sprint,
          ],
          workText: l10n.programSprintWork,
        ),
        _IntervalTable(
          title: l10n.programTempoTitle,
          note: l10n.programTempoNote,
          blocks: <IntervalBlock>[
            for (final ComplexWeek week in weeks) week.tempo,
          ],
          workText: l10n.programTempoWork,
        ),
      ],
    );
  }
}

class _StrengthTable extends StatelessWidget {
  const _StrengthTable({required this.schedule});

  final ProgramSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool hasPhases = schedule.strengthPhaseWeeks > 0;
    return ProgramTable(
      title: l10n.programStrengthTitle,
      note: l10n.programStrengthNote,
      columns: <String>[
        l10n.programWeek,
        if (hasPhases) l10n.programPhase,
        for (final StrengthLift lift in schedule.lifts)
          switch (lift) {
            StrengthLift.pullUp => l10n.programStrengthPullUp,
            StrengthLift.dip => l10n.programStrengthDip,
            StrengthLift.deadlift => l10n.programStrengthDeadlift,
            StrengthLift.squat => l10n.programStrengthSquat,
          },
        l10n.programSets,
      ],
      rows: <List<String>>[
        for (final StrengthWeek week in schedule.strengthWeeks)
          <String>[
            '${week.week}',
            if (hasPhases)
              week.isStrengthPhase
                  ? l10n.programPhaseStrength
                  : l10n.programPhaseComplex,
            for (final double load in week.loadsKg.values)
              l10n.programKg(programWeight(l10n.localeName, load)),
            week.isDeload ? l10n.programSetsDeload : l10n.programSetsRegular,
          ],
      ],
    );
  }
}

class _EmomTable extends StatelessWidget {
  const _EmomTable({required this.weeks, required this.level});

  final List<ComplexWeek> weeks;
  final StandardLevel level;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ProgramTable(
      title: l10n.programEmomTitle,
      note: l10n.programEmomNote,
      columns: <String>[
        l10n.programWeek,
        l10n.programEmomTargets,
        l10n.programEmomBlock,
        l10n.programEmomTotal,
        l10n.programEmomChange,
      ],
      rows: <List<String>>[
        for (final ComplexWeek week in weeks)
          <String>[
            '${week.week}',
            week.emom.targets
                .map((EmomTarget target) => _target(l10n, target))
                .join('\n'),
            l10n.programMinutes(week.emom.blockMinutes),
            l10n.programMinutes(week.emom.totalMinutes),
            _change(l10n, week.emom),
          ],
      ],
    );
  }

  String _target(AppLocalizations l10n, EmomTarget target) {
    final String name = standardMoveTitle(l10n, target.exercise.moveFor(level));
    final int? repetitions = target.repetitions;
    return repetitions == null
        ? l10n.programEmomTargetByFeel(name)
        : l10n.programEmomTarget(name, repetitions);
  }

  String _change(AppLocalizations l10n, EmomWeek week) {
    final String change = switch (week.change) {
      EmomChange.start => l10n.programEmomStartWeek,
      EmomChange.longerBlock => l10n.programEmomLongerBlock,
      EmomChange.moreRepetitions => l10n.programEmomMoreRepetitions,
    };
    return week.addedExercise ? l10n.programEmomAddedExercise(change) : change;
  }
}

class _EmomLoadsTable extends StatelessWidget {
  const _EmomLoadsTable({required this.loads, required this.level});

  static const List<ProgramExercise> _order = <ProgramExercise>[
    ProgramExercise.pullUp,
    ProgramExercise.burpee,
    ProgramExercise.dip,
    ProgramExercise.legRaise,
    ProgramExercise.squat,
    ProgramExercise.lunge,
  ];

  final GoldEmomLoads? loads;
  final StandardLevel level;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ProgramTable(
      columns: <String>[
        l10n.programExercise,
        l10n.programLoad,
        l10n.programLastMinute,
      ],
      rows: <List<String>>[
        for (final ProgramExercise exercise in _order)
          <String>[
            standardMoveTitle(l10n, exercise.moveFor(level)),
            _load(l10n, exercise),
            switch (exercise) {
              ProgramExercise.pullUp ||
              ProgramExercise.burpee => l10n.programLastMinuteMaximum,
              ProgramExercise.dip => l10n.programLastMinuteDip,
              ProgramExercise.legRaise => l10n.programLastMinuteLegRaise,
              ProgramExercise.squat => l10n.programLastMinuteSquat,
              ProgramExercise.lunge => l10n.programLastMinuteLunge,
            },
          ],
      ],
    );
  }

  String _load(AppLocalizations l10n, ProgramExercise exercise) {
    final GoldEmomLoads? loads = this.loads;
    if (loads == null) {
      return l10n.programLoadLevelRules;
    }
    return switch (exercise) {
      ProgramExercise.pullUp ||
      ProgramExercise.dip => l10n.programLoadBodyWeight,
      ProgramExercise.burpee => l10n.programKg('${loads.dumbbellKg}'),
      ProgramExercise.legRaise => l10n.programLoadPlate(loads.plateKg),
      ProgramExercise.squat => l10n.programLoadKettlebell(loads.kettlebellKg),
      ProgramExercise.lunge => l10n.programLoadBarbell(loads.barbellKg),
    };
  }
}

class _SimulationTable extends StatelessWidget {
  const _SimulationTable({required this.weeks, required this.level});

  final List<ComplexWeek> weeks;
  final StandardLevel level;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ProgramTable(
      title: l10n.programSimulationTitle,
      note: level == StandardLevel.gold
          ? l10n.programSimulationNote
          : '${l10n.programSimulationNote}\n${l10n.programSimulationLevelNote}',
      columns: <String>[
        l10n.programWeek,
        l10n.programExerciseCount,
        l10n.programExercises,
        l10n.programWorkAndRest,
      ],
      rows: <List<String>>[
        for (final ComplexWeek week in weeks)
          <String>[
            '${week.week}',
            '${week.exercises.length}',
            week.exercises
                .map(
                  (ProgramExercise exercise) =>
                      standardMoveTitle(l10n, exercise.moveFor(level)),
                )
                .join('\n'),
            programClock(week.simulationWork),
          ],
      ],
    );
  }
}

class _IntervalTable extends StatelessWidget {
  const _IntervalTable({
    required this.title,
    required this.note,
    required this.blocks,
    required this.workText,
  });

  final String title;
  final String note;
  final List<IntervalBlock> blocks;
  final String Function(int seconds) workText;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ProgramTable(
      title: title,
      note: note,
      columns: <String>[
        l10n.programWeek,
        l10n.programWindow,
        l10n.programWork,
        l10n.programRest,
        l10n.programCount,
      ],
      rows: <List<String>>[
        for (final (int index, IntervalBlock block) in blocks.indexed)
          <String>[
            '${index + 1}',
            programClock(block.window),
            workText(block.work.inSeconds),
            programClock(block.rest),
            '${block.count}',
          ],
      ],
    );
  }
}
