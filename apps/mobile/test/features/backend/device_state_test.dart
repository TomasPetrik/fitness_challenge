import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:fitness_challenge/features/backend/data/device_state_payload.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('profile payload keeps onboarding and drops an empty body', () {
    const profile = AthleteProfile(
      ageYears: 34,
      sex: Sex.female,
      standards: <TrainingStandard>[
        TrainingStandard.bronze,
        TrainingStandard.gold,
      ],
      weightKg: 61,
      restingBpm: 58,
    );
    final encoded = profileToApi(profile);
    expect(encoded['age_years'], 34);
    expect(encoded['sex'], 'female');
    expect(encoded['standards'], <String>['bronze', 'gold']);
    expect(encoded['weight_kg'], 61);
    expect(encoded['resting_bpm'], 58);

    final decoded = profileFromApi(encoded);
    expect(decoded, profile);
    expect(profileFromApi(null), isNull);
  });

  test('settings payload sends only choices that were made', () {
    expect(const AppSettings().isEmpty, isTrue);
    expect(const AppSettings(theme: 'dark').toJson(), <String, Object?>{
      'theme': 'dark',
    });

    final phone = const AppSettings(languageChosen: true);
    expect(phone.toJson(), <String, Object?>{'language': null});
    expect(phone.isEmpty, isFalse);

    final restored = AppSettings.fromApi(<String, Object?>{
      'theme': 'light',
      'units': 'imperial',
      'language': null,
      'sound': false,
      'vibrate': true,
      'lead_seconds': 8,
    });
    expect(restored, isNotNull);
    expect(restored!.theme, 'light');
    expect(restored.units, 'imperial');
    expect(restored.languageChosen, isTrue);
    expect(restored.language, isNull);
    expect(restored.sound, isFalse);
    expect(restored.vibrate, isTrue);
    expect(restored.leadSeconds, 8);
  });

  test('a theme-only body does not count as a language choice', () {
    final settings = AppSettings.fromApi(<String, Object?>{'theme': 'light'});
    expect(settings?.languageChosen, isFalse);
    expect(settings?.language, isNull);
  });
}
