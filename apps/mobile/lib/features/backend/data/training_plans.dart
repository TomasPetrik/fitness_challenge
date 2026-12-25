import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/speed_fit_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';

/// The last setup of each training, as stored for one device.
final class TrainingPlans {
  const TrainingPlans({
    this.emom,
    this.strength,
    this.cardio,
    this.speedFit,
    this.intervals = const <TrainingKind, IntervalPlan>{},
    this.calendar,
    this.programInputs,
  });

  final EmomPlan? emom;
  final StrengthPlan? strength;

  /// Sprint, 30-minute intervals, and zone 2. Each type keeps its own setup.
  final CardioSetup? cardio;

  /// Set only from the training program.
  final SpeedFitPlan? speedFit;

  /// Gold, Silver, and Bronze. Each keeps its own intervals.
  final Map<TrainingKind, IntervalPlan> intervals;

  /// The training plan being followed. It travels with the setups it wrote.
  final ProgramCalendar? calendar;

  /// What was typed into the plan calculator. A set plan has its own copy, so
  /// a later edit does not change it.
  final ProgramInputs? programInputs;

  bool get isEmpty =>
      emom == null &&
      strength == null &&
      cardio == null &&
      speedFit == null &&
      intervals.isEmpty &&
      calendar == null &&
      programInputs == null;

  bool has(TrainingKind kind) {
    return switch (kind) {
      TrainingKind.emom => emom != null,
      TrainingKind.strength => strength != null,
      TrainingKind.cardio => cardio != null,
      TrainingKind.gold ||
      TrainingKind.silver ||
      TrainingKind.bronze => intervals.containsKey(kind),
      TrainingKind.speedFit => speedFit != null,
      TrainingKind.lightCardio => false,
    };
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      if (emom != null) 'emom': emom!.toJson(),
      if (strength != null) 'strength': strength!.toJson(),
      if (cardio != null) 'cardio': cardio!.toJson(),
      if (speedFit != null) 'speedFit': speedFit!.toJson(),
      for (final MapEntry<TrainingKind, IntervalPlan> entry
          in intervals.entries)
        if (entry.key != TrainingKind.cardio)
          entry.key.name: entry.value.toJson(),
      if (calendar != null) 'calendar': calendar!.toJson(),
      if (programInputs != null) 'programInputs': programInputs!.toJson(),
    };
  }

  /// Drops a training whose JSON this app cannot use. The others stay.
  static TrainingPlans fromApi(Object? raw) {
    if (raw is! Map) {
      return const TrainingPlans();
    }
    EmomPlan? emom;
    StrengthPlan? strength;
    CardioSetup? cardio;
    SpeedFitPlan? speedFit;
    ProgramCalendar? calendar;
    ProgramInputs? programInputs;
    final Map<TrainingKind, IntervalPlan> intervals =
        <TrainingKind, IntervalPlan>{};
    for (final MapEntry<Object?, Object?> entry in raw.entries) {
      final Object? key = entry.key;
      if (key is! String) {
        continue;
      }
      switch (key) {
        case 'emom':
          emom = EmomPlan.tryParse(entry.value);
        case 'strength':
          strength = StrengthPlan.tryParse(entry.value);
        case 'cardio':
          cardio = CardioSetup.tryParse(entry.value);
        case 'speedFit':
          speedFit = SpeedFitPlan.tryParse(entry.value);
        case 'calendar':
          calendar = ProgramCalendar.tryParse(entry.value);
        case 'programInputs':
          programInputs = ProgramInputs.tryParse(entry.value);
        case 'gold' || 'silver' || 'bronze':
          final IntervalPlan? plan = IntervalPlan.tryParse(entry.value);
          if (plan != null) {
            intervals[TrainingKindLabel.parse(key)] = plan;
          }
      }
    }
    return TrainingPlans(
      emom: emom,
      strength: strength,
      cardio: cardio,
      speedFit: speedFit,
      intervals: intervals,
      calendar: calendar,
      programInputs: programInputs,
    );
  }
}

/// A plan already chosen on this phone stays. A download only fills the
/// trainings this phone has not saved yet.
TrainingPlans plansToApply({
  required TrainingPlans local,
  required TrainingPlans remote,
}) {
  return TrainingPlans(
    emom: local.emom == null ? remote.emom : null,
    strength: local.strength == null ? remote.strength : null,
    cardio: local.cardio == null ? remote.cardio : null,
    speedFit: local.speedFit == null ? remote.speedFit : null,
    intervals: <TrainingKind, IntervalPlan>{
      for (final MapEntry<TrainingKind, IntervalPlan> entry
          in remote.intervals.entries)
        if (!local.intervals.containsKey(entry.key)) entry.key: entry.value,
    },
    calendar: local.calendar == null ? remote.calendar : null,
    programInputs: local.programInputs == null ? remote.programInputs : null,
  );
}
