import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:fitness_challenge/features/backend/data/settings_sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a known device with no local choices loads settings', () {
    expect(
      settingsSyncPlan(deviceKnown: true, localEmpty: true),
      SettingsSyncPlan.download,
    );
  });

  test('the first registration does not load settings', () {
    expect(
      settingsSyncPlan(deviceKnown: false, localEmpty: true),
      SettingsSyncPlan.skip,
    );
  });

  test('a phone that already chose settings uploads them', () {
    expect(
      settingsSyncPlan(deviceKnown: true, localEmpty: false),
      SettingsSyncPlan.upload,
    );
    expect(
      settingsSyncPlan(deviceKnown: false, localEmpty: false),
      SettingsSyncPlan.upload,
    );
  });

  test('a downloaded strap note is not restored', () {
    final AppSettings? settings = AppSettings.fromApi(<String, Object?>{
      'theme': 'light',
      'straps': 'Polar H10',
    });

    expect(settings, isNotNull);
    expect(settings!.theme, 'light');
    expect(settings.straps, isNull);
    expect(settings.toJson().containsKey('straps'), isFalse);
  });
}
