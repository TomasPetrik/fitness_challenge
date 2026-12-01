import 'dart:convert';
import 'dart:io';

/// Remembers a chosen language. `null` means the phone language.
final class LocalePreferenceStore {
  LocalePreferenceStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'locale.json';
  static const supported = <String>['en', 'sk', 'ru', 'ar'];

  Future<bool> hasSaved() async {
    final file = await _file();
    return file.existsSync();
  }

  Future<String?> load() async {
    final file = await _file();
    if (!file.existsSync()) {
      return null;
    }
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return null;
      }
      final code = decoded['language'];
      if (code is! String || !supported.contains(code)) {
        return null;
      }
      return code;
    } on FormatException {
      return null;
    }
  }

  Future<void> save(String? languageCode) async {
    final file = await _file();
    final payload = jsonEncode(<String, String?>{'language': languageCode});
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(payload, flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
