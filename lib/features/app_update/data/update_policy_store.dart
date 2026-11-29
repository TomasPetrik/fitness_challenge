import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';

class UpdatePolicyStore {
  UpdatePolicyStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'update_policy.json';

  Future<UpdatePolicy?> read() async {
    final file = await _file();
    if (!file.existsSync()) {
      return null;
    }
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map) {
      return null;
    }
    return UpdatePolicy.fromJson(Map<String, Object?>.from(decoded));
  }

  Future<void> write(UpdatePolicy policy) async {
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(policy.toJson()), flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}
