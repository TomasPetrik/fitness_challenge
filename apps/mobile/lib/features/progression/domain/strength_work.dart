import 'dart:math' as math;

import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_weight_parse.dart';

/// Share of the one-repetition maximum that can be lifted 1, 2, 3… times.
///
/// Three to five repetitions are the table of chapter 2.2.1 A in the program:
/// 93, 90 and 87 %. The rest continues the same NSCA Training Load Chart.
const List<double> _shareOfMax = <double>[
  1,
  0.95,
  0.93,
  0.90,
  0.87,
  0.85,
  0.83,
  0.80,
  0.77,
  0.75,
];

/// Estimated maximum from [loadKg] lifted [repetitions] times.
///
/// Pull-ups and dips count the body as well. The result is again only the
/// added weight, as in the program: (body + added) ÷ share − body.
double estimatedMax(
  double loadKg,
  int repetitions, {
  double addedBodyWeightKg = 0,
}) {
  final int index = repetitions.clamp(1, _shareOfMax.length) - 1;
  return (addedBodyWeightKg + loadKg) / _shareOfMax[index] - addedBodyWeightKg;
}

/// True for lifts whose written weight hangs on the body.
bool liftAddsBodyWeight(String move) {
  return move == StandardMove.strengthChin.name ||
      move == StandardMove.strengthDip.name;
}

/// Kilograms written for a lift. A pull-up or a dip can be done with zero.
double? liftLoadKg(String raw, {required bool addsBodyWeight}) {
  final double? kilograms = strengthWeightKilograms(raw);
  if (kilograms != null || !addsBodyWeight) {
    return kilograms;
  }
  return RegExp(r'^0+([.,]0+)?\s*(kg|lb)?$').hasMatch(raw.trim()) ? 0 : null;
}

/// Strength shown in one training: the maximum estimated from every set, and
/// the mean of them. Each repetition of each set counts, but one more adds
/// about three percent, not a third as it does in volume.
double? shownStrength(
  double loadKg,
  Iterable<int?> sets, {
  double addedBodyWeightKg = 0,
}) {
  var sum = 0.0;
  var count = 0;
  for (final int? repetitions in sets) {
    if (repetitions == null || repetitions <= 0) {
      continue;
    }
    sum += estimatedMax(
      loadKg,
      repetitions,
      addedBodyWeightKg: addedBodyWeightKg,
    );
    count++;
  }
  return count == 0 ? null : math.max(0, sum / count);
}

/// Kilograms times the repetitions logged across the sets of one lift.
double? strengthLiftVolume(String weight, List<int?> reps) {
  final double? kilograms = strengthWeightKilograms(weight);
  if (kilograms == null) {
    return null;
  }
  var total = 0;
  for (final int? rep in reps) {
    if (rep != null && rep > 0) {
      total += rep;
    }
  }
  return total <= 0 ? null : kilograms * total;
}
