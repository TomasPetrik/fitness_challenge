import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_schedule.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_text.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

String programPhaseTitle(AppLocalizations l10n, ProgramPhase phase) {
  return switch (phase) {
    ProgramPhase.strength => l10n.programPhaseTitleStrength,
    ProgramPhase.complex => l10n.programPhaseTitleComplex,
    ProgramPhase.finalMonth => l10n.programPhaseTitleFinalMonth,
  };
}

String programPhaseStart(AppLocalizations l10n, ProgramPhase phase) {
  return switch (phase) {
    ProgramPhase.strength => l10n.programPhaseStrengthStart,
    ProgramPhase.complex => l10n.programPhaseComplexStart,
    ProgramPhase.finalMonth => l10n.programPhaseFinalMonthStart,
  };
}

String programPartTitle(AppLocalizations l10n, ProgramPart part) {
  return switch (part) {
    ProgramPart.strengthA => l10n.programPartStrengthLetter('A'),
    ProgramPart.strengthB => l10n.programPartStrengthLetter('B'),
    ProgramPart.strengthC => l10n.programPartStrengthLetter('C'),
    ProgramPart.strength => l10n.programPartStrength,
    ProgramPart.halfStrength => l10n.programPartHalfStrength,
    ProgramPart.emom => 'EMOM',
    ProgramPart.halfEmom => l10n.programPartHalfEmom,
    ProgramPart.speedFit => 'SpeedFIT',
    ProgramPart.sprint => l10n.programPartSprint,
    ProgramPart.tempo || ProgramPart.longTempo => l10n.programPartTempo,
    ProgramPart.simulation => l10n.programPartSimulation,
    ProgramPart.easySimulation => l10n.programPartEasySimulation,
    ProgramPart.competitionTest => l10n.programPartCompetitionTest,
    ProgramPart.mobilityCardio => l10n.programPartMobilityCardio,
    ProgramPart.lightCardio => l10n.programPartLightCardio,
  };
}

/// Everything trained that day: "Sila + SpeedFIT + Šprinty".
String programDayTitle(AppLocalizations l10n, List<ProgramPart> parts) {
  return parts.isEmpty
      ? l10n.programDayRest
      : parts
            .map((ProgramPart part) => programPartTitle(l10n, part))
            .join(' + ');
}

/// One or two words for a small tile, taken from the main training.
String programDayShortTitle(AppLocalizations l10n, List<ProgramPart> parts) {
  return switch (parts.firstOrNull) {
    null => l10n.programDayRest,
    ProgramPart.halfStrength => '${l10n.programPartStrength} + EMOM',
    ProgramPart.tempo || ProgramPart.longTempo => l10n.programShortTempo,
    ProgramPart.simulation ||
    ProgramPart.easySimulation => l10n.programPartSimulation,
    ProgramPart.lightCardio => l10n.programPartLightCardio,
    final ProgramPart part => programPartTitle(l10n, part),
  };
}

/// The main training for a day of a month. Empty on a day off.
String programDayMark(AppLocalizations l10n, List<ProgramPart> parts) {
  return switch (parts.firstOrNull) {
    null => '',
    ProgramPart.halfStrength => l10n.programPartStrength,
    ProgramPart.tempo || ProgramPart.longTempo => l10n.programShortTempo,
    ProgramPart.simulation ||
    ProgramPart.easySimulation => l10n.programMarkSimulation,
    ProgramPart.competitionTest => l10n.programMarkTest,
    ProgramPart.lightCardio ||
    ProgramPart.mobilityCardio => l10n.programMarkCardio,
    final ProgramPart part => programPartTitle(l10n, part),
  };
}

/// Null on a day off.
Color? programDayColor(
  List<ProgramPart> parts,
  StandardLevel level,
  AppPalette palette,
) {
  final ProgramPart? first = parts.firstOrNull;
  return first == null
      ? null
      : protocolMarkColor(first.kindFor(level), palette);
}

String _localeOf(BuildContext context) {
  return Localizations.localeOf(context).toLanguageTag();
}

/// "Po", "Mon".
String programWeekday(BuildContext context, DateTime date) {
  return toBeginningOfSentenceCase(
    DateFormat.E(_localeOf(context)).format(date),
  );
}

/// "Pondelok 4. januára", "Monday, January 4".
String programLongDate(BuildContext context, DateTime date) {
  return toBeginningOfSentenceCase(
    DateFormat.MMMMEEEEd(_localeOf(context)).format(date),
  );
}

/// "4. januára", "January 4".
String programDate(BuildContext context, DateTime date) {
  return DateFormat.MMMMd(_localeOf(context)).format(date);
}

/// An exercise with its planned weight or repetitions a minute.
typedef ProgramExerciseDetail = ({String name, String? value});

/// Exercises, numbers, and length of one part in one week.
final class ProgramPartDetail {
  const ProgramPartDetail._({
    required this.exercises,
    required this.summary,
    required this.length,
    this.hint,
  });

  factory ProgramPartDetail.of(
    AppLocalizations l10n, {
    required ProgramPart part,
    required int week,
    required ProgramSchedule schedule,
    required StandardLevel level,
  }) {
    final TrainingPlans plans = programDayPlans(
      schedule: schedule,
      level: level,
      week: week,
      parts: <ProgramPart>[part],
      isNewWeek: true,
      current: const TrainingPlans(),
      now: DateTime(0),
    );
    ProgramExerciseDetail exercise(StandardMove move, [String? value]) =>
        (name: standardMoveTitle(l10n, move), value: value);
    switch (part.kindFor(level)) {
      case TrainingKind.strength:
        final StrengthPlan plan = plans.strength!;
        return ProgramPartDetail._(
          exercises: <ProgramExerciseDetail>[
            for (final StandardMove move in plan.moves)
              exercise(move, _load(l10n, plan.program?.loadsKg[move])),
          ],
          summary: l10n.programSetsCount(plan.sets),
          length: _strengthLength(plan),
          hint: _accessory(
            l10n,
            part,
            isDeload: schedule.strengthWeekOf(week).isDeload,
          ),
        );
      case TrainingKind.emom:
        final EmomPlan plan = plans.emom!;
        final int minutes = plan.counts.fold(
          0,
          (int sum, int count) => sum + count,
        );
        return ProgramPartDetail._(
          exercises: <ProgramExerciseDetail>[
            for (final EmomSlot slot in plan.slots)
              exercise(slot.move, switch (slot.repetitions) {
                null => null,
                final int count => '$count×',
              }),
          ],
          summary: l10n.cardioMinutes(minutes),
          length: Duration(minutes: minutes),
        );
      case TrainingKind.speedFit:
        return ProgramPartDetail._(
          exercises: const <ProgramExerciseDetail>[],
          summary: l10n.programSpeedFitDetail(
            plans.speedFit!.repetitions.join(' / '),
          ),
          length: _speedFitLength,
        );
      case TrainingKind.cardio || TrainingKind.lightCardio:
        final CardioSetup setup = plans.cardio!;
        final IntervalPlan? intervals = setup.interval;
        return ProgramPartDetail._(
          exercises: const <ProgramExerciseDetail>[],
          summary: part == ProgramPart.mobilityCardio
              ? l10n.programZoneDetail(setup.zone.minutes)
              : intervals == null
              ? l10n.programLightCardioDetail
              : l10n.programIntervalDetail(
                  intervals.rounds,
                  intervals.work.inSeconds,
                  programClock(intervals.work + intervals.rest),
                ),
          length: setup.length,
          hint: part == ProgramPart.mobilityCardio
              ? l10n.programMobilityHint
              : null,
        );
      case TrainingKind.gold || TrainingKind.silver || TrainingKind.bronze:
        final IntervalPlan plan = plans.intervals[level.kind]!;
        return ProgramPartDetail._(
          exercises: <ProgramExerciseDetail>[
            for (final StandardMove move in plan.moves) exercise(move),
          ],
          summary: l10n.programSimulationDetail(
            programClock(plan.work),
            programClock(plan.rest),
          ),
          length: plan.length,
          hint: switch (part) {
            ProgramPart.easySimulation => l10n.programEasySimulationHint,
            ProgramPart.competitionTest => l10n.programCompetitionTestHint,
            _ => null,
          },
        );
    }
  }

  /// Warm-up before the first lift, and the warm-up sets of each next one.
  static const Duration _warmup = Duration(minutes: 30);
  static const Duration _liftWarmup = Duration(minutes: 5);

  /// The whole visit with both warm-ups, 90 minutes for five sets. The timer
  /// of the session counts only the sets, the rests, and the cooldown.
  static Duration _strengthLength(StrengthPlan plan) =>
      _warmup +
      _liftWarmup * (plan.moves.length - 1) +
      plan.length -
      AdvancedTimer.strengthCooldownLength;

  /// Three attempts with three to five minutes of rest between them.
  static const Duration _speedFitLength = Duration(minutes: 15);

  final List<ProgramExerciseDetail> exercises;
  final String summary;
  final Duration length;
  final String? hint;

  /// Zero is a pull-up or a dip without added weight.
  static String? _load(AppLocalizations l10n, double? kg) => switch (kg) {
    null => null,
    0 => l10n.programLoadBodyWeight,
    _ => l10n.programKg(programWeight(l10n.localeName, kg)),
  };

  /// Variant 2 of the strength phase. The app only names these exercises.
  static String? _accessory(
    AppLocalizations l10n,
    ProgramPart part, {
    required bool isDeload,
  }) {
    final String? exercises = switch (part) {
      ProgramPart.strengthA => l10n.programAccessoryA,
      ProgramPart.strengthB => l10n.programAccessoryB,
      ProgramPart.strengthC => l10n.programAccessoryC,
      _ => null,
    };
    return exercises == null
        ? null
        : l10n.programAccessory(isDeload ? 2 : 3, exercises);
  }
}

/// Length of the whole day. More trainings are rounded to five minutes, one
/// alone keeps its own length.
int programDayMinutes(Iterable<ProgramPartDetail> details) {
  final Duration total = details.fold(
    Duration.zero,
    (Duration sum, ProgramPartDetail detail) => sum + detail.length,
  );
  final int step = details.length == 1 ? 1 : 5;
  return (total.inSeconds / 60 / step).ceil() * step;
}
