import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';

/// Bronze, then silver, then gold.
const List<TrainingStandard> standardsByDifficulty = <TrainingStandard>[
  TrainingStandard.bronze,
  TrainingStandard.silver,
  TrainingStandard.gold,
];

/// Age, sex, weight, and the standards chosen during onboarding.
///
/// Age and sex set the maximum heart rate. Weight is used for calories.
/// The standards are the competition trainings shown on the dashboard.
final class AthleteProfile {
  const AthleteProfile({
    required this.ageYears,
    required this.sex,
    required this.standards,
    this.weightKg,
    this.restingBpm,
  });

  static const int minimumWeightKg = 30;
  static const int maximumWeightKg = 250;

  final int ageYears;
  final Sex sex;

  /// One or more of bronze, silver, and gold, easiest first.
  final List<TrainingStandard> standards;

  /// Body weight in kilograms. Null until onboarding collects it.
  final int? weightKg;
  final int? restingBpm;

  HeartRateProfile get heartRate {
    return HeartRateProfile(
      ageYears: ageYears,
      sex: sex,
      restingBpm: restingBpm,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'ageYears': ageYears,
      'sex': sex.name,
      'standards': <String>[
        for (final TrainingStandard standard in standards) standard.name,
      ],
      'weightKg': weightKg,
      'restingBpm': restingBpm,
    };
  }

  static AthleteProfile? decode(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final Map<Object?, Object?> json = Map<Object?, Object?>.from(raw);
    final Object? age = json['ageYears'];
    final Object? sexName = json['sex'];
    final Object? levels = json['standards'];
    if (age is! int || levels is! List) {
      return null;
    }
    final Sex? sex = switch (sexName) {
      'male' => Sex.male,
      'female' => Sex.female,
      _ => null,
    };
    if (sex == null) {
      return null;
    }
    final List<TrainingStandard> picked = <TrainingStandard>[];
    for (final Object? level in levels) {
      final TrainingStandard? standard = trainingStandardFromName(level);
      if (standard == null) {
        return null;
      }
      picked.add(standard);
    }
    final List<TrainingStandard> standards = orderedStandards(picked);
    if (standards.isEmpty) {
      return null;
    }
    final int? weightKg = _weightKg(json['weightKg']);
    final Object? resting = json['restingBpm'];
    final int? restingBpm;
    if (resting == null) {
      restingBpm = null;
    } else if (resting is int) {
      restingBpm = resting;
    } else {
      return null;
    }
    return AthleteProfile(
      ageYears: clampHeartRateAge(age),
      sex: sex,
      standards: standards,
      weightKg: weightKg,
      restingBpm: restingBpm,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AthleteProfile &&
        other.ageYears == ageYears &&
        other.sex == sex &&
        other.weightKg == weightKg &&
        other.restingBpm == restingBpm &&
        _sameStandards(other.standards, standards);
  }

  @override
  int get hashCode => Object.hash(
    ageYears,
    sex,
    weightKg,
    restingBpm,
    Object.hashAll(standards),
  );
}

/// Easiest first. Drops duplicates and unknown extras.
List<TrainingStandard> orderedStandards(Iterable<TrainingStandard> selected) {
  return <TrainingStandard>[
    for (final TrainingStandard standard in standardsByDifficulty)
      if (selected.contains(standard)) standard,
  ];
}

TrainingStandard? trainingStandardFromName(Object? raw) {
  return switch (raw) {
    'gold' => TrainingStandard.gold,
    'silver' => TrainingStandard.silver,
    'bronze' => TrainingStandard.bronze,
    _ => null,
  };
}

int? _weightKg(Object? raw) {
  final int? weight = switch (raw) {
    final int value => value,
    final double value => value.round(),
    _ => null,
  };
  if (weight == null) {
    return null;
  }
  if (weight < AthleteProfile.minimumWeightKg) {
    return AthleteProfile.minimumWeightKg;
  }
  if (weight > AthleteProfile.maximumWeightKg) {
    return AthleteProfile.maximumWeightKg;
  }
  return weight;
}

bool _sameStandards(List<TrainingStandard> left, List<TrainingStandard> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) {
      return false;
    }
  }
  return true;
}
