import 'dart:math' as math;

/// Days from the start of the preparation to its last day, both included.
///
/// The plan is calculated in weeks. Four to six days over the last full week
/// are a week of their own, fewer repeat the numbers of the last one.
final class ProgramPeriod {
  const ProgramPeriod(this.start, this.dayCount);

  ProgramPeriod.weeks(DateTime start, int weeks)
    : this(start, weeks * daysPerWeek);

  ProgramPeriod.until(DateTime start, DateTime end)
    : this(start, daysBetween(start, end) + 1);

  static const int daysPerWeek = 7;

  /// The plan counts a month as four weeks.
  static const int daysPerMonth = 4 * daysPerWeek;

  /// The plan has no shorter preparation than four weeks.
  static const int minimumDays = 3 * daysPerWeek + _daysOfOwnWeek;

  /// Twelve months of four weeks, the longest one in the calculator.
  static const int maximumDays = 48 * daysPerWeek;

  /// The last weeks are always the complex phase. All before is strength.
  static const int maximumComplexWeeks = 12;

  static const int _daysOfOwnWeek = 4;

  final DateTime start;
  final int dayCount;

  static bool allows(DateTime start, DateTime end) {
    final int days = daysBetween(start, end) + 1;
    return days >= minimumDays && days <= maximumDays;
  }

  DateTime get end => addDays(start, dayCount - 1);

  /// Null when the days do not make whole months of the plan.
  int? get wholeMonths =>
      dayCount % daysPerMonth == 0 ? dayCount ~/ daysPerMonth : null;

  int get fullWeeks => dayCount ~/ daysPerWeek;
  int get extraDays => dayCount % daysPerWeek;

  /// Weeks with numbers of their own.
  int get weekCount => fullWeeks + (extraDays >= _daysOfOwnWeek ? 1 : 0);

  /// Weeks in the calendar, with a short last one.
  int get calendarWeekCount => fullWeeks + (extraDays > 0 ? 1 : 0);

  int get complexWeekCount => math.min(weekCount, maximumComplexWeeks);
  int get strengthWeekCount => weekCount - complexWeekCount;
}

/// Calendar days, so a change to summer time does not shift them.
int daysBetween(DateTime from, DateTime to) {
  return DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// "2027-01-04".
String dateToText(DateTime date) {
  String two(int value) => '$value'.padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

/// Local date without time, or null.
DateTime? dateFromText(Object? raw) {
  final DateTime? date = raw is String ? DateTime.tryParse(raw) : null;
  return date == null ? null : DateTime(date.year, date.month, date.day);
}
