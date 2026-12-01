import 'dart:convert';
import 'dart:io';

final class TimerCuePreferences {
  const TimerCuePreferences({
    this.sound = true,
    this.vibrate = false,
    this.leadSeconds,
  });

  final bool sound;
  final bool vibrate;

  /// Null until the countdown length has been stored.
  final int? leadSeconds;
}

/// Remembers the timer sound and vibration switches across launches.
final class TimerCuePreferenceStore {
  TimerCuePreferenceStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'timer_cues.json';

  Future<bool> hasSaved() async {
    final file = await _file();
    return file.existsSync();
  }

  Future<TimerCuePreferences> load() async {
    final file = await _file();
    if (!file.existsSync()) {
      return const TimerCuePreferences();
    }
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return const TimerCuePreferences();
      }
      final json = Map<String, dynamic>.from(decoded);
      final sound = json['sound'];
      final vibrate = json['vibrate'];
      final lead = json['leadSeconds'];
      return TimerCuePreferences(
        sound: sound is bool ? sound : true,
        vibrate: vibrate is bool ? vibrate : false,
        leadSeconds: lead is int && lead >= 3 && lead <= 10 ? lead : null,
      );
    } on FormatException {
      return const TimerCuePreferences();
    }
  }

  Future<void> save(TimerCuePreferences preferences) async {
    final file = await _file();
    final payload = jsonEncode(<String, Object>{
      'sound': preferences.sound,
      'vibrate': preferences.vibrate,
      if (preferences.leadSeconds != null)
        'leadSeconds': preferences.leadSeconds!,
    });
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(payload, flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
