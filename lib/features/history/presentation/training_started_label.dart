import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Clock and day of a finished training.
///
/// The last seven days use the weekday name: `14:44 Piatok`.
/// Older days use `14:44 4.12.2026`.
String trainingStartedLabel(
  BuildContext context,
  DateTime startedAt, {
  DateTime? now,
}) {
  return trainingStartedText(
    startedAt: startedAt,
    locale: Localizations.localeOf(context).toString(),
    now: now ?? DateTime.now(),
  );
}

String trainingStartedText({
  required DateTime startedAt,
  required String locale,
  required DateTime now,
}) {
  final DateTime local = startedAt.toLocal();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime day = DateTime(local.year, local.month, local.day);
  final String clock = DateFormat('HH:mm', locale).format(local);
  final DateTime oldestNamed = today.subtract(const Duration(days: 6));
  if (!day.isBefore(oldestNamed)) {
    return '$clock ${_weekday(local, locale)}';
  }
  return '$clock ${day.day}.${day.month}.${day.year}';
}

String _weekday(DateTime local, String locale) {
  final String name = DateFormat.EEEE(locale).format(local);
  if (name.isEmpty) {
    return name;
  }
  return name[0].toUpperCase() + name.substring(1);
}
