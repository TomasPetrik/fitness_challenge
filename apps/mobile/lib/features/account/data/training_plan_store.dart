import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/account/domain/training_plan.dart';

/// On-disk copy of the last fetched training plan per catalog product id.
class TrainingPlanStore {
  TrainingPlanStore(this._directory);

  final Future<Directory> Function() _directory;

  static String _safeFileStem(String productId) {
    return productId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }

  Future<TrainingPlanDocument?> read(String productId) async {
    try {
      final File file = await _file(productId);
      if (!file.existsSync()) {
        return null;
      }
      final Object? body = jsonDecode(await file.readAsString());
      return TrainingPlanDocument.fromJson(body);
    } on Object {
      return null;
    }
  }

  Future<void> writeRaw(String productId, Object? raw) async {
    if (raw == null) {
      return;
    }
    final File file = await _file(productId);
    final File temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(raw), flush: true);
    await temporary.rename(file.path);
  }

  Future<void> clearAll() async {
    try {
      final Directory directory = await _directory();
      await for (final FileSystemEntity entry in directory.list()) {
        if (entry is File && entry.path.contains('training_plan_')) {
          await entry.delete();
        }
      }
    } on Object {
      // Missing directory is already empty.
    }
  }

  Future<File> _file(String productId) async {
    final Directory directory = await _directory();
    return File('${directory.path}/training_plan_${_safeFileStem(productId)}.json');
  }
}