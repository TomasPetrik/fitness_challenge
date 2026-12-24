import 'package:drift/drift.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';

/// Server `updated_at` per training id, stored beside the drift row.
extension TrainingServerClock on HistoryDatabase {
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