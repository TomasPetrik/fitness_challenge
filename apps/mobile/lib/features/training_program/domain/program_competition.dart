import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';

/// The days right before a competition, chapter 3.9.3 of the PROFESIONÁL
/// plan. The index is the number of days left, so the first one is the
/// competition itself. All days before them follow the usual week.
const List<List<ProgramPart>> _daysBeforeCompetition = <List<ProgramPart>>[
  <ProgramPart>[],
  <ProgramPart>[ProgramPart.mobilityCardio],
  <ProgramPart>[ProgramPart.competitionTest],
  <ProgramPart>[ProgramPart.halfStrength, ProgramPart.sprint],
  <ProgramPart>[ProgramPart.lightCardio],
];

/// Trainings [daysLeft] days before the competition. [parts] is what the
/// usual week has on that day.
List<ProgramPart> partsBeforeCompetition(
  List<ProgramPart> parts,
  int daysLeft,
) {
  return isFixedBeforeCompetition(daysLeft)
      ? _daysBeforeCompetition[daysLeft]
      : parts;
}

/// These days have a fixed place, so no training moves to them or away.
bool isFixedBeforeCompetition(int daysLeft) =>
    daysLeft < _daysBeforeCompetition.length;
