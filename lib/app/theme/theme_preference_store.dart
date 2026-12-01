import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

/// Remembers whether the app is in the daylight or night theme.
final class ThemePreferenceStore {
  ThemePreferenceStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'theme.json';

  Future<bool> hasSaved() async {
    final file = await _file();
    return file.existsSync();
  }

  Future<ThemeMode> load() async {
    final file = await _file();
    if (!file.existsSync()) {
      return ThemeMode.dark;
    }
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return ThemeMode.dark;
      }
      return decoded['mode'] == 'light' ? ThemeMode.light : ThemeMode.dark;
    } on FormatException {
      return ThemeMode.dark;
    }
  }

  Future<void> save(ThemeMode mode) async {
    final file = await _file();
    final payload = jsonEncode(<String, String>{
      'mode': mode == ThemeMode.light ? 'light' : 'dark',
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
