import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';

int? caloriesForAthlete(
  AthleteProfile? profile, {
  required TrainingKind kind,
  required List<HeartRateMeasurement> samples,
  required DateTime startedAt,
  required DateTime endedAt,
  CardioModality? modality,
}) {
  if (profile == null) {
    return null;
  }
  return burnedKilocalories(
    kind: kind,
    sex: profile.sex,
    ageYears: profile.ageYears,
    weightKg: profile.weightKg,
    samples: samples,
    startedAt: startedAt,
    endedAt: endedAt,
    modality: modality,
  );
}

/// Kilocalories for one finished training.
///
/// A chest strap uses the Keytel equation on each recorded beat, then a
/// coefficient that corrects the known overestimate during strength work.
/// Without a strap, a MET for the training kind stands in for the heart rate.
int? burnedKilocalories({
  required TrainingKind kind,
  required Sex sex,
  required int ageYears,
  required int? weightKg,
  required List<HeartRateMeasurement> samples,
  required DateTime startedAt,
  required DateTime endedAt,
  CardioModality? modality,
}) {
  if (weightKg == null || endedAt.isBefore(startedAt)) {
    return null;
  }
  final duration = endedAt.difference(startedAt);
  if (duration <= Duration.zero) {
    return null;
  }
  final fromHeart = _fromHeartRate(
    samples: samples,
    sex: sex,
    ageYears: ageYears,
    weightKg: weightKg,
  );
  final kcal = fromHeart > 0
      ? fromHeart * _heartRateCoefficient(kind)
      : _metabolic(kind, modality) *
            weightKg *
            duration.inMilliseconds /
            3600000;
  final rounded = kcal.round();
  return rounded < 1 ? null : rounded;
}

/// kcal/min. Negative results from a very low heart rate count as zero.
double keytelKilocaloriesPerMinute({
  required Sex sex,
  required int heartRate,
  required int ageYears,
  required int weightKg,
}) {
  final raw = switch (sex) {
    Sex.male =>
      -55.0969 + 0.6309 * heartRate + 0.1988 * weightKg + 0.2017 * ageYears,
    Sex.female =>
      -20.4022 + 0.4472 * heartRate - 0.1263 * weightKg + 0.074 * ageYears,
  };
  final perMinute = raw / 4.184;
  return perMinute < 0 ? 0 : perMinute;
}

double _fromHeartRate({
  required List<HeartRateMeasurement> samples,
  required Sex sex,
  required int ageYears,
  required int weightKg,
}) {
  if (samples.length < 2) {
    return 0;
  }
  final ordered = List<HeartRateMeasurement>.of(samples)
    ..sort(
      (HeartRateMeasurement a, HeartRateMeasurement b) =>
          a.timestamp.compareTo(b.timestamp),
    );
  var total = 0.0;
  for (var index = 0; index < ordered.length - 1; index++) {
    final current = ordered[index];
    final gap = ordered[index + 1].timestamp.difference(current.timestamp);
    if (gap <= Duration.zero || gap > const Duration(seconds: 15)) {
      continue;
    }
    if (current.bpm < 30 || current.bpm > 230) {
      continue;
    }
    final perMinute = keytelKilocaloriesPerMinute(
      sex: sex,
      heartRate: current.bpm,
      ageYears: ageYears,
      weightKg: weightKg,
    );
    total += perMinute * gap.inMilliseconds / 60000;
  }
  return total;
}

/// Keytel was fitted on a treadmill and a bike. Strength work raises the
/// heart more than it raises oxygen use, so those sessions are scaled down.
double _heartRateCoefficient(TrainingKind kind) {
  return switch (kind) {
    TrainingKind.cardio || TrainingKind.lightCardio => 1,
    TrainingKind.gold || TrainingKind.silver || TrainingKind.bronze => 0.9,
    TrainingKind.emom || TrainingKind.strength || TrainingKind.speedFit => 0.8,
  };
}

/// Average MET across the session, including the rests typical of that kind.
double _metabolic(TrainingKind kind, CardioModality? modality) {
  return switch (kind) {
    TrainingKind.cardio => switch (modality) {
      CardioModality.airBike => 12,
      CardioModality.skiErg => 12.5,
      CardioModality.rowing => 12,
      CardioModality.running => 11,
      CardioModality.bike => 10,
      CardioModality.crossCountry => 12,
      CardioModality.jumpRope => 12,
      null => 11,
    },
    // Steady zone-2 work, easier than the interval sessions.
    TrainingKind.lightCardio => 6,
    // Five short sets and long rests.
    TrainingKind.strength => 4.2,
    TrainingKind.emom || TrainingKind.speedFit => 8,
    // Equal work and rest.
    TrainingKind.gold || TrainingKind.silver || TrainingKind.bronze => 6,
  };
}
