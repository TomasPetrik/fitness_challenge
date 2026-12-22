import 'dart:async';

import 'package:fitness_challenge/features/history/data/history_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The only on-disk history database in the app.
final historyDatabaseProvider = Provider<HistoryDatabase>((Ref ref) {
  final HistoryDatabase database = HistoryDatabase(openHistoryDatabase());
  ref.onDispose(() {
    unawaited(database.close());
  });
  return database;
});
