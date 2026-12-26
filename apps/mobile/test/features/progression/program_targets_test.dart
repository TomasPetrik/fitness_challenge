import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/strength_work.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:flutter_test/flutter_test.dart';

/// 180 kg in the deadlift and 80 kg of body weight are the example of the
/// program, which starts at 80 % of the maximum.
final ProgramCalendar _calendar = ProgramCalendar(
  productId: 'professional',
  startDate: DateTime(2026, 6, 1),
  inputs: const ProgramInputs(length: PreparationLength.threeMonths),
);

void main() {
  test('three to five repetitions follow the table of the program', () {
    expect(estimatedMax(93, 3), closeTo(100, 1e-9));
    expect(estimatedMax(90, 4), closeTo(100, 1e-9));
    expect(estimatedMax(87, 5), closeTo(100, 1e-9));
    // A pull-up lifts the body too: (80 + 13) / 0.93 - 80.
    expect(estimatedMax(13, 3, addedBodyWeightKg: 80), closeTo(20, 1e-9));
  });

  test('one repetition more is a small gain, not a third', () {
    final double three = shownStrength(100, const <int?>[3, 3, 3])!;
    final double four = shownStrength(100, const <int?>[4, 4, 4])!;
    expect(four / three, closeTo(93 / 90, 1e-9));
    expect(shownStrength(100, const <int?>[null, 0]), isNull);
  });

  test('the strength plan spans three to five repetitions', () {
    final ProgramTargets targets = ProgramTargets(_calendar);
    final ProgressTarget first = targets.strengthTarget('strengthDeadlift', 1)!;

    // 80 % of 180 kg is 144 kg, which rounds to the plates as 145 or 142.5.
    expect(first.low, closeTo(144 / 0.93, 2.8));
    expect(first.high / first.low, closeTo(0.93 / 0.87, 1e-9));
    expect(targets.testedMax('strengthDeadlift'), 180);

    final List<ProgressBandPoint> band = targets.strengthBand(
      'strengthDeadlift',
    );
    expect(band.first.target, first);
    expect(band.last.target.high, greaterThan(180));
    expect(band.last.at.isAfter(band.first.at), isTrue);
    expect(targets.strengthTarget('goldChin', 1), isNull);
  });

  test('the EMOM minimum is the plan of two weeks before', () {
    final ProgramTargets targets = ProgramTargets(_calendar);
    final List<ProgressBandPoint> band = targets.emomBand('goldChin');

    expect(band.length, greaterThan(4));
    for (final ProgressBandPoint point in band) {
      expect(point.target.low, lessThanOrEqualTo(point.target.high));
      expect(point.target.low, greaterThanOrEqualTo(1));
    }
    final int week = targets.weekOf(band[4].at)!;
    expect(
      targets.emomTarget('goldChin', week)!.low,
      closeTo(targets.emomTarget('goldChin', week - 2)!.high, 1e-9),
    );
  });

  test('a day outside of the program has no plan', () {
    final ProgramTargets targets = ProgramTargets(_calendar);
    expect(targets.weekOf(DateTime(2026, 5, 31)), isNull);
    expect(targets.weekOf(DateTime(2026, 6, 1, 20)), 1);
    expect(targets.weekOf(DateTime(2027, 6, 1)), isNull);
  });

  test('a training is judged against its week', () {
    final ProgramTargets targets = ProgramTargets(_calendar);
    final double low = targets.strengthTarget('strengthDeadlift', 1)!.low;
    final int planned = (low * 0.93).round();

    TrainingProgress lifted(int kilograms, int repetitions) => trainingProgress(
      <SavedTraining>[
        SavedTraining(
          id: 'one',
          startedAt: DateTime(2026, 6, 1, 18),
          endedAt: DateTime(2026, 6, 1, 19),
          samples: const <HeartRateMeasurement>[],
          kind: TrainingKind.strength,
          exerciseMoves: const <String>['strengthDeadlift'],
          exerciseWeights: <String>['$kilograms kg'],
          exerciseSetReps: <List<int?>>[
            <int?>[repetitions, repetitions, repetitions],
          ],
        ),
      ],
      targets: targets,
      now: DateTime(2026, 6, 2),
    );

    ProgressVerdict? verdict(TrainingProgress progress) =>
        progress.sections.single.metrics.single.verdict;
    expect(verdict(lifted(planned - 5, 3)), ProgressVerdict.below);
    expect(verdict(lifted(planned, 4)), ProgressVerdict.within);
    expect(verdict(lifted(planned + 10, 5)), ProgressVerdict.above);

    final TrainingProgress behind = lifted(planned - 5, 3);
    expect(behind.plan, (keeping: 0, compared: 1));
    expect(behind.week, 1);
  });
}
