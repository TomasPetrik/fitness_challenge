import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/history/data/training_sync_digest.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Tracks which trainings need upload and the last known server digests.
final class TrainingHistorySyncState {
  TrainingHistorySyncState(this._directory);

  final Future<Directory> Function() _directory;

  static const String _fileName = 'training_history_sync_state.json';

  Future<TrainingHistorySyncSnapshot> read() async {
    final File file = await _file();
    if (!file.existsSync()) {
      return const TrainingHistorySyncSnapshot();
    }
    try {
      final Object? decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return const TrainingHistorySyncSnapshot();
      }
      final Map<String, dynamic> map = Map<String, dynamic>.from(decoded);
      final Set<String> dirty = <String>{
        for (final Object? id
            in (map['dirtyIds'] as List<Object?>? ?? const <Object>[]))
          if (id is String && id.isNotEmpty) id,
      };
      final Map<String, String> digests = <String, String>{};
      final Object? rawDigests = map['digests'];
      if (rawDigests is Map) {
        for (final MapEntry<Object?, Object?> entry in rawDigests.entries) {
          if (entry.key is String && entry.value is String) {
            digests[entry.key! as String] = entry.value! as String;
          }
        }
      }
      DateTime? lastPull;
      final Object? pull = map['lastPullAt'];
      if (pull is String && pull.isNotEmpty) {
        lastPull = DateTime.tryParse(pull);
      }
      return TrainingHistorySyncSnapshot(
        dirtyIds: dirty,
        digests: digests,
        lastPullAt: lastPull,
      );
    } on Object {
      return const TrainingHistorySyncSnapshot();
    }
  }

  Future<void> write(TrainingHistorySyncSnapshot snapshot) async {
    final File file = await _file();
    final String payload = jsonEncode(<String, Object?>{
      'dirtyIds': snapshot.dirtyIds.toList()..sort(),
      'digests': snapshot.digests,
      if (snapshot.lastPullAt != null)
        'lastPullAt': snapshot.lastPullAt!.toUtc().toIso8601String(),
    });
    final File temporary = File('${file.path}.tmp');
    await temporary.writeAsString(payload, flush: true);
    await temporary.rename(file.path);
  }

  Future<void> markDirty(String id) async {
    final TrainingHistorySyncSnapshot snap = await read();
    if (snap.dirtyIds.contains(id)) {
      return;
    }
    await write(
      snap.copyWith(dirtyIds: <String>{...snap.dirtyIds, id}),
    );
  }

  Future<void> rememberDigest(SavedTraining training) async {
    final String digest = trainingSyncDigestForSaved(training);
    final TrainingHistorySyncSnapshot snap = await read();
    if (snap.digests[training.id] == digest) {
      return;
    }
    await write(
      snap.copyWith(digests: <String, String>{
        ...snap.digests,
        training.id: digest,
      }),
    );
  }

  Future<void> clearDirty(Iterable<String> ids) async {
    final Set<String> remove = <String>{...ids};
    if (remove.isEmpty) {
      return;
    }
    final TrainingHistorySyncSnapshot snap = await read();
    final Set<String> next = <String>{...snap.dirtyIds}..removeAll(remove);
    if (next.length == snap.dirtyIds.length) {
      return;
    }
    await write(snap.copyWith(dirtyIds: next));
  }

  Future<File> _file() async {
    final Directory directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}

final class TrainingHistorySyncSnapshot {
  const TrainingHistorySyncSnapshot({
    this.dirtyIds = const <String>{},
    this.digests = const <String, String>{},
    this.lastPullAt,
  });

  final Set<String> dirtyIds;
  final Map<String, String> digests;
  final DateTime? lastPullAt;

  TrainingHistorySyncSnapshot copyWith({
    Set<String>? dirtyIds,
    Map<String, String>? digests,
    DateTime? lastPullAt,
    bool clearLastPull = false,
  }) {
    return TrainingHistorySyncSnapshot(
      dirtyIds: dirtyIds ?? this.dirtyIds,
      digests: digests ?? this.digests,
      lastPullAt: clearLastPull ? null : (lastPullAt ?? this.lastPullAt),
    );
  }
}

final trainingHistorySyncStateProvider = Provider<TrainingHistorySyncState>((
  Ref ref,
) {
  return TrainingHistorySyncState(getApplicationDocumentsDirectory);
});