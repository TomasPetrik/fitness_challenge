import 'dart:convert';
import 'dart:io';

final class TimerCuePreferences {
  const TimerCuePreferences({this.sound = true, this.vibrate = false});

  final bool sound;
  final bool vibrate;
}

/// Remembers the timer sound and vibration switches across launches.
final class TimerCuePreferenceStore {
  TimerCuePreferenceStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'timer_cues.json';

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
      return TimerCuePreferences(
        sound: sound is bool ? sound : true,
        vibrate: vibrate is bool ? vibrate : false,
      );
    } on FormatException {
      return const TimerCuePreferences();
    }
  }

  Future<void> save(TimerCuePreferences preferences) async {
    final file = await _file();
    final payload = jsonEncode(<String, bool>{
      'sound': preferences.sound,
      'vibrate': preferences.vibrate,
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
