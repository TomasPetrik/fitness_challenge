import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/app/units/measurement_system.dart';

/// Remembers whether weights are shown in kilograms or pounds.
final class MeasurementPreferenceStore {
  MeasurementPreferenceStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'units.json';

  Future<bool> hasSaved() async {
    final file = await _file();
    return file.existsSync();
  }

  Future<MeasurementSystem> load() async {
    final file = await _file();
    if (!file.existsSync()) {
      return MeasurementSystem.metric;
    }
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return MeasurementSystem.metric;
      }
      return decoded['system'] == 'imperial'
          ? MeasurementSystem.imperial
          : MeasurementSystem.metric;
    } on FormatException {
      return MeasurementSystem.metric;
    }
  }

  Future<void> save(MeasurementSystem system) async {
    final file = await _file();
    final payload = jsonEncode(<String, String>{
      'system': system == MeasurementSystem.imperial ? 'imperial' : 'metric',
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
