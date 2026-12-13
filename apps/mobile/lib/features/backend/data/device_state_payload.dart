import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';

Map<String, Object?> profileToApi(AthleteProfile profile) {
  return <String, Object?>{
    'age_years': profile.ageYears,
    'sex': profile.sex.name,
    'standards': <String>[
      for (final standard in profile.standards) standard.name,
    ],
    'weight_kg': profile.weightKg,
    'resting_bpm': profile.restingBpm,
  };
}

AthleteProfile? profileFromApi(Object? raw) {
  if (raw is! Map) {
    return null;
  }
  final Map<Object?, Object?> json = Map<Object?, Object?>.from(raw);
  return AthleteProfile.decode(<String, Object?>{
    'ageYears': json['age_years'],
    'sex': json['sex'],
    'standards': json['standards'],
    'weightKg': json['weight_kg'],
    'restingBpm': json['resting_bpm'],
  });
}
