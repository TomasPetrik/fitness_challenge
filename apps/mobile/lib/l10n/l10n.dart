import 'package:fitness_challenge/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

export 'package:fitness_challenge/l10n/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// English when the phone language is not one of the four shipped languages.
Locale resolveAppLocale(Locale? locale) {
  return switch (locale?.languageCode) {
    'en' || 'sk' || 'ru' || 'ar' => Locale(locale!.languageCode),
    _ => const Locale('en'),
  };
}

AppLocalizations localizationsFor(Locale? override) {
  return lookupAppLocalizations(resolveAppLocale(override ?? _deviceLocale()));
}

Locale _deviceLocale() {
  try {
    return WidgetsBinding.instance.platformDispatcher.locale;
  } on Object {
    return const Locale('en');
  }
}
