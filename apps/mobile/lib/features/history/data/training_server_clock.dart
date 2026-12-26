import 'package:drift/drift.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';

/// Server `updated_at` per training id, and whether the server still misses
/// the names of its exercises. Both are stored beside the drift row.
extension TrainingServerClock on HistoryDatabase {
  /// Trainings stored before the names of the exercises were uploaded.
  Future<Set<String>> trainingsWithUnsentMoves() async {
    final List<QueryRow> rows = await customSelect(
      'SELECT client_id FROM trainings WHERE moves_unsent = 1',
    ).get();
    return <String>{
      for (final QueryRow row in rows) row.read<String>('client_id'),
    };
  }

  Future<void> markMovesSent(String clientId) async {
    await customUpdate(
      'UPDATE trainings SET moves_unsent = 0 WHERE client_id = ?',
      variables: <Variable<Object>>[Variable<String>(clientId)],
    );
  }

  Future<DateTime?> readServerUpdatedAt(String clientId) async {
    final List<QueryRow> rows = await customSelect(
      'SELECT server_updated_at_us AS at_us FROM trainings WHERE client_id = ?',
      variables: <Variable<Object>>[Variable<String>(clientId)],
    ).get();
    if (rows.isEmpty) {
      return null;
    }
    final int? micros = rows.single.readNullable<int>('at_us');
    if (micros == null) {
      return null;
    }
    return DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true);
  }

  Future<void> writeServerUpdatedAt(String clientId, DateTime at) async {
    await customUpdate(
      'UPDATE trainings SET server_updated_at_us = ? WHERE client_id = ?',
      variables: <Variable<Object>>[
        Variable<int>(at.toUtc().microsecondsSinceEpoch),
        Variable<String>(clientId),
      ],
    );
  }
}