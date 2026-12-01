import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_store.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saves and loads age, sex, and standards in difficulty order', () async {
    final Directory directory = await Directory.systemTemp.createTemp(
      'athlete_store',
    );
    addTearDown(() => directory.delete(recursive: true));
    final AthleteProfileStore store = AthleteProfileStore(
      () async => directory,
    );
    const AthleteProfile profile = AthleteProfile(
      ageYears: 34,
      sex: Sex.female,
      standards: <TrainingStandard>[
        TrainingStandard.gold,
        TrainingStandard.bronze,
      ],
      restingBpm: 58,
      weightKg: 61,
    );

    await store.save(profile);

    final StoredAthleteProfile loaded = await store.load();
    expect(
      loaded,
      isA<StoredAthleteReady>().having(
        (StoredAthleteReady ready) => ready.profile,
        'profile',
        const AthleteProfile(
          ageYears: 34,
          sex: Sex.female,
          standards: <TrainingStandard>[
            TrainingStandard.bronze,
            TrainingStandard.gold,
          ],
          restingBpm: 58,
          weightKg: 61,
        ),
      ),
    );
  });

  test('a missing profile can suggest the previous standard', () async {
    final Directory directory = await Directory.systemTemp.createTemp(
      'athlete_store',
    );
    addTearDown(() => directory.delete(recursive: true));
    await File(
      '${directory.path}/progression_goal.json',
    ).writeAsString(jsonEncode(<String, String>{'standard': 'silver'}));

    final StoredAthleteProfile loaded = await AthleteProfileStore(
      () async => directory,
    ).load();

    expect(
      loaded,
      isA<StoredAthleteMissing>().having(
        (StoredAthleteMissing missing) => missing.suggested,
        'suggested',
        <TrainingStandard>[TrainingStandard.silver],
      ),
    );
  });

  test('rejects a profile without a known sex or standard', () {
    expect(
      AthleteProfile.decode(<String, Object?>{
        'ageYears': 30,
        'sex': 'other',
        'standards': <String>['gold'],
      }),
      isNull,
    );
    expect(
      AthleteProfile.decode(<String, Object?>{
        'ageYears': 5,
        'sex': 'male',
        'standards': <String>['bronze'],
      })?.ageYears,
      HeartRateLimits.minimumAge,
    );
  });
}
