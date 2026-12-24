import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final pendingPlanUploadProvider = Provider<PendingPlanUpload>((Ref ref) {
  return PendingPlanUpload(getApplicationDocumentsDirectory);
});

/// Marks training setups changed on this phone that the account does not have.
/// It outlives a restart, so a change made offline is not replaced by the
/// older copy from the account.
final class PendingPlanUpload {
  PendingPlanUpload(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'training_plans_pending';

  Future<bool> isSet() async {
    try {
      return (await _file()).existsSync();
    } on Object {
      return false;
    }
  }

  Future<void> set() async {
    try {
      await (await _file()).writeAsString('1', flush: true);
    } on Object {
      // Without the mark the next start behaves as before.
    }
  }

  Future<void> clear() async {
    try {
      final File file = await _file();
      if (file.existsSync()) {
        await file.delete();
      }
    } on Object {
      // The same setups are sent once more.
    }
  }

  Future<File> _file() async => File('${(await _directory()).path}/$_fileName');
}
