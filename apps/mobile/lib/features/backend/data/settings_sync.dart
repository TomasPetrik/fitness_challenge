import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/app/locale/locale_preference_store.dart';
import 'package:fitness_challenge/app/theme/theme_mode_controller.dart';
import 'package:fitness_challenge/app/theme/theme_preference_store.dart';
import 'package:fitness_challenge/app/units/measurement_preference_store.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/entry/account_data_sync.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What startup does with settings.
enum SettingsSyncPlan { upload, download, skip }

/// A phone that already chose settings sends them. Settings are loaded only
/// when this launch found a device the server already knew and the phone
/// itself has not chosen any yet. A first registration still sends the
/// defaults the settings screen is already showing.
SettingsSyncPlan settingsSyncPlan({
  required bool deviceKnown,
  required bool localEmpty,
}) {
  if (!localEmpty) {
    return SettingsSyncPlan.upload;
  }
  if (deviceKnown) {
    return SettingsSyncPlan.download;
  }
  return SettingsSyncPlan.skip;
}

/// A phone that already chose settings sends them. A later launch of a device
/// the server already knows takes the server copy when this phone has none.
Future<void> syncAppSettings(Ref ref, {bool allowUpload = true}) async {
  final EntryRecord record = await ref.read(entryStoreProvider).load();
  final String? email = ref
      .read(accountControllerProvider)
      .asData
      ?.value
      ?.email;
  if (entryRecordBlocksAccountDataDownload(record, email)) {
    return;
  }
  final FitnessApi api = ref.read(fitnessApiProvider);
  final bool known;
  try {
    known = await api.deviceAlreadyKnown();
  } on Object {
    return;
  }
  final AppSettings chosen = await _chosenSettings(ref);
  final AppSettings effective = await _effectiveSettings(ref);
  switch (settingsSyncPlan(deviceKnown: known, localEmpty: chosen.isEmpty)) {
    case SettingsSyncPlan.upload:
    case SettingsSyncPlan.skip:
      if (!allowUpload) {
        return;
      }
      await _upload(api, effective.withStraps(await _strapNote(ref)));
      return;
    case SettingsSyncPlan.download:
      final AppSettings? remote;
      try {
        remote = await api.downloadSettings();
      } on Object {
        return;
      }
      if (remote == null || remote.isEmpty) {
        await _upload(api, effective.withStraps(await _strapNote(ref)));
        return;
      }
      await applyDownloadedAppSettings(ref, remote);
  }
}

/// Applies account settings on this phone (sign-in and startup download).
Future<void> applyDownloadedAppSettings(Ref ref, AppSettings settings) async {
  await _apply(ref, settings);
}

/// Reads settings from the signed-in account and applies them when present.
Future<void> pullAppSettingsFromAccount(Ref ref) async {
  final EntryRecord record = await ref.read(entryStoreProvider).load();
  final String? email = ref
      .read(accountControllerProvider)
      .asData
      ?.value
      ?.email;
  if (entryRecordBlocksAccountDataDownload(record, email)) {
    return;
  }
  final FitnessApi api = ref.read(fitnessApiProvider);
  final AppSettings? remote;
  try {
    remote = await api.downloadSettings();
  } on Object {
    return;
  }
  if (remote == null || remote.isEmpty) {
    return;
  }
  await applyDownloadedAppSettings(ref, remote);
}

Future<void> _upload(FitnessApi api, AppSettings settings) async {
  try {
    await api.uploadSettings(settings);
  } on Object {
    // The files stay on the phone and upload on the next start.
  }
}

/// The strap list as text, or null when it could not be read.
Future<String?> _strapNote(Ref ref) async {
  try {
    return strapListText(await ref.read(savedStrapsStoreProvider).read());
  } on Object {
    return null;
  }
}

/// Values the settings screen is showing, including defaults that were never
/// written to a file. A missing language means the phone language.
AppSettings effectiveAppSettings({
  required ThemeMode theme,
  required MeasurementSystem units,
  required String? language,
  required TimerCuePreferences cues,
}) {
  const AdvancedTimer defaults = AdvancedTimer();
  return AppSettings(
    theme: theme == ThemeMode.light ? 'light' : 'dark',
    units: units == MeasurementSystem.imperial ? 'imperial' : 'metric',
    language: language,
    languageChosen: true,
    sound: cues.sound,
    vibrate: cues.vibrate,
    leadSeconds: cues.leadSeconds ?? defaults.leadSeconds,
  );
}

Future<AppSettings> _effectiveSettings(Ref ref) async {
  final ThemeMode theme = await ref.read(themePreferenceStoreProvider).load();
  final MeasurementSystem units = await ref
      .read(measurementPreferenceStoreProvider)
      .load();
  final String? language = await ref.read(localePreferenceStoreProvider).load();
  final TimerCuePreferences cues = await ref
      .read(timerCuePreferenceStoreProvider)
      .load();
  return effectiveAppSettings(
    theme: theme,
    units: units,
    language: language,
    cues: cues,
  );
}

Future<AppSettings> _chosenSettings(Ref ref) async {
  final ThemePreferenceStore themes = ref.read(themePreferenceStoreProvider);
  final MeasurementPreferenceStore units = ref.read(
    measurementPreferenceStoreProvider,
  );
  final LocalePreferenceStore locales = ref.read(localePreferenceStoreProvider);
  final TimerCuePreferenceStore cues = ref.read(
    timerCuePreferenceStoreProvider,
  );
  final bool themeSaved = await themes.hasSaved();
  final bool unitsSaved = await units.hasSaved();
  final bool localeSaved = await locales.hasSaved();
  final bool cuesSaved = await cues.hasSaved();
  final ThemeMode theme = await themes.load();
  final MeasurementSystem system = await units.load();
  final String? language = await locales.load();
  final TimerCuePreferences timer = await cues.load();
  return AppSettings(
    theme: themeSaved ? (theme == ThemeMode.light ? 'light' : 'dark') : null,
    units: unitsSaved
        ? (system == MeasurementSystem.imperial ? 'imperial' : 'metric')
        : null,
    language: language,
    languageChosen: localeSaved,
    sound: cuesSaved ? timer.sound : null,
    vibrate: cuesSaved ? timer.vibrate : null,
    leadSeconds: cuesSaved ? timer.leadSeconds : null,
  );
}

Future<void> _apply(Ref ref, AppSettings settings) async {
  final String? theme = settings.theme;
  if (theme != null) {
    await ref
        .read(themeModeProvider.notifier)
        .adoptRemote(theme == 'light' ? ThemeMode.light : ThemeMode.dark);
  }
  final String? units = settings.units;
  if (units != null) {
    await ref
        .read(measurementSystemProvider.notifier)
        .adoptRemote(
          units == 'imperial'
              ? MeasurementSystem.imperial
              : MeasurementSystem.metric,
        );
  }
  if (settings.languageChosen) {
    await ref.read(localeProvider.notifier).adoptRemote(settings.language);
  }
  if (settings.sound != null ||
      settings.vibrate != null ||
      settings.leadSeconds != null) {
    await ref
        .read(advancedTimerProvider.notifier)
        .adoptRemote(
          TimerCuePreferences(
            sound: settings.sound ?? true,
            vibrate: settings.vibrate ?? false,
            leadSeconds: settings.leadSeconds,
          ),
        );
  }
}
