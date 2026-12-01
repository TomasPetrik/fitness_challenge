import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Preferences the settings screen can change.
///
/// A null field was never chosen on this phone. [languageChosen] with a null
/// [language] means the phone language, which is itself a choice.
final class AppSettings {
  const AppSettings({
    this.theme,
    this.units,
    this.language,
    this.languageChosen = false,
    this.sound,
    this.vibrate,
    this.leadSeconds,
    this.straps,
  });

  /// `light` or `dark`.
  final String? theme;

  /// `metric` or `imperial`.
  final String? units;

  /// `en`, `sk`, `ru`, `ar`, or null when the phone language is chosen.
  final String? language;
  final bool languageChosen;
  final bool? sound;
  final bool? vibrate;
  final int? leadSeconds;

  /// Chest-strap names, sent for the admin page only. A download never
  /// restores this list.
  final String? straps;

  /// Keeps [straps] out unless [note] was read. Null leaves the server note.
  AppSettings withStraps(String? note) {
    if (note == null) {
      return this;
    }
    return AppSettings(
      theme: theme,
      units: units,
      language: language,
      languageChosen: languageChosen,
      sound: sound,
      vibrate: vibrate,
      leadSeconds: leadSeconds,
      straps: note,
    );
  }

  bool get isEmpty => toJson().isEmpty;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      if (theme != null) 'theme': theme,
      if (units != null) 'units': units,
      if (languageChosen) 'language': language,
      if (sound != null) 'sound': sound,
      if (vibrate != null) 'vibrate': vibrate,
      if (leadSeconds != null) 'lead_seconds': leadSeconds,
      if (straps != null) 'straps': straps,
    };
  }

  static AppSettings? fromApi(Object? raw) {
    if (raw == null) {
      return null;
    }
    if (raw is! Map) {
      return null;
    }
    final Map<Object?, Object?> json = Map<Object?, Object?>.from(raw);
    final String? theme = _choice(json, 'theme', const <String>[
      'light',
      'dark',
    ]);
    final String? units = _choice(json, 'units', const <String>[
      'metric',
      'imperial',
    ]);
    final bool languageChosen = json.containsKey('language');
    final String? language = languageChosen
        ? _choice(json, 'language', const <String>['en', 'sk', 'ru', 'ar'])
        : null;
    if (languageChosen && json['language'] != null && language == null) {
      return null;
    }
    final bool? sound = _flag(json, 'sound');
    final bool? vibrate = _flag(json, 'vibrate');
    final int? leadSeconds = _lead(json['lead_seconds']);
    if (json.containsKey('sound') && sound == null) {
      return null;
    }
    if (json.containsKey('vibrate') && vibrate == null) {
      return null;
    }
    if (json.containsKey('lead_seconds') && leadSeconds == null) {
      return null;
    }
    return AppSettings(
      theme: theme,
      units: units,
      language: language,
      languageChosen: languageChosen,
      sound: sound,
      vibrate: vibrate,
      leadSeconds: leadSeconds,
    );
  }
}

/// Sends one settings change. The default keeps tests off the network.
final appSettingsPublisherProvider = Provider<void Function(AppSettings)>((
  Ref ref,
) {
  return (AppSettings settings) {};
});

String? _choice(Map<Object?, Object?> json, String key, List<String> allowed) {
  final Object? value = json[key];
  if (value is! String || !allowed.contains(value)) {
    return null;
  }
  return value;
}

bool? _flag(Map<Object?, Object?> json, String key) {
  final Object? value = json[key];
  if (value is bool) {
    return value;
  }
  return null;
}

int? _lead(Object? raw) {
  if (raw is! int || raw < 3 || raw > 10) {
    return null;
  }
  return raw;
}
