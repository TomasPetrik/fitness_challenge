import 'package:drift/drift.dart';

/// Stores [DateTime] as UTC microseconds since the Unix epoch.
///
/// Drift's default [DateTime] column keeps whole seconds and drops the UTC
/// flag. Heart-rate samples need microsecond precision, and the training
/// digest hashes those timestamps.
final class UtcMicrosConverter extends TypeConverter<DateTime, int> {
  const UtcMicrosConverter();

  @override
  DateTime fromSql(int fromDb) {
    return DateTime.fromMicrosecondsSinceEpoch(fromDb, isUtc: true);
  }

  @override
  int toSql(DateTime value) {
    return value.toUtc().microsecondsSinceEpoch;
  }
}
