import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';

/// What is on disk before the in-memory profile exists.
sealed class StoredAthleteProfile {
  const StoredAthleteProfile();
}

final class StoredAthleteReady extends StoredAthleteProfile {
  const StoredAthleteReady(this.profile);

  final AthleteProfile profile;
}

final class StoredAthleteMissing extends StoredAthleteProfile {
  const StoredAthleteMissing({this.suggested = const <TrainingStandard>[]});

  /// A standard saved by the previous single-choice file, if there was one.
  final List<TrainingStandard> suggested;
}

class AthleteProfileStore {
  AthleteProfileStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'athlete_profile.json';
  static const _legacyFileName = 'progression_goal.json';

  Future<StoredAthleteProfile> load() async {
    final Directory directory = await _directory();
    final File file = File('${directory.path}/$_fileName');
    try {
      final Object? raw = jsonDecode(await file.readAsString());
      final AthleteProfile? profile = AthleteProfile.decode(raw);
      if (profile == null) {
        return StoredAthleteMissing(suggested: await _legacy(directory));
      }
      return StoredAthleteReady(profile);
    } on FormatException {
      return const StoredAthleteMissing();
    } on FileSystemException {
      return StoredAthleteMissing(suggested: await _legacy(directory));
    }
  }

  Future<void> save(AthleteProfile profile) async {
    final Directory directory = await _directory();
    final File file = File('${directory.path}/$_fileName');
    final File temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(profile.toJson()), flush: true);
    await temporary.rename(file.path);
  }

  Future<void> delete() async {
    final Directory directory = await _directory();
    final File file = File('${directory.path}/$_fileName');
    if (file.existsSync()) {
      await file.delete();
    }
  }

  Future<List<TrainingStandard>> _legacy(Directory directory) async {
    final File file = File('${directory.path}/$_legacyFileName');
    try {
      final Object? raw = jsonDecode(await file.readAsString());
      if (raw is! Map) {
        return const <TrainingStandard>[];
      }
      final Map<Object?, Object?> json = Map<Object?, Object?>.from(raw);
      final TrainingStandard? standard = trainingStandardFromName(
        json['standard'],
      );
      if (standard == null) {
        return const <TrainingStandard>[];
      }
      return <TrainingStandard>[standard];
    } on FormatException {
      return const <TrainingStandard>[];
    } on FileSystemException {
      return const <TrainingStandard>[];
    }
  }
}
