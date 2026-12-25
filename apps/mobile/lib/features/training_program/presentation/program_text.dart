import 'package:intl/intl.dart';

/// Load without a unit: 16.25, 16,25, 145.
String programWeight(String locale, double kg) {
  return NumberFormat('0.##', locale).format(kg);
}

/// Minutes and seconds: 1:05.
String programClock(Duration duration) {
  final String seconds = '${duration.inSeconds % 60}'.padLeft(2, '0');
  return '${duration.inMinutes}:$seconds';
}
