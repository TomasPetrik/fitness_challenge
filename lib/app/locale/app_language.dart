/// A language the app can show, named as its country.
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.countryCode,
    required this.countryName,
  });

  final String code;
  final String countryCode;

  /// Country name in that country's own language.
  final String countryName;

  String get flag => _countryFlag(countryCode);
}

const List<AppLanguage> appLanguages = <AppLanguage>[
  AppLanguage(code: 'en', countryCode: 'GB', countryName: 'United Kingdom'),
  AppLanguage(code: 'sk', countryCode: 'SK', countryName: 'Slovensko'),
  AppLanguage(code: 'ru', countryCode: 'RU', countryName: 'Россия'),
  AppLanguage(code: 'ar', countryCode: 'SA', countryName: 'السعودية'),
];

AppLanguage appLanguageFor(String languageCode) {
  for (final AppLanguage language in appLanguages) {
    if (language.code == languageCode) {
      return language;
    }
  }
  return appLanguages.first;
}

String _countryFlag(String countryCode) {
  final String upper = countryCode.toUpperCase();
  return String.fromCharCodes(
    upper.codeUnits.map((int unit) => unit + 0x1F1A5),
  );
}
