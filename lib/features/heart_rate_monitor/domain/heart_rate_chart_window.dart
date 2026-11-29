/// Visible time range of the live heart-rate chart.
///
/// The axis is five minutes wide. Until that span has elapsed the trace grows
/// from the left. Each time it reaches the right edge, the window jumps so
/// the current instant sits at 75 percent and the right quarter is empty again.
final class HeartRateChartWindow {
  const HeartRateChartWindow({required this.start, required this.end});

  static const Duration span = Duration(minutes: 5);
  static const double liveFraction = 0.75;

  final DateTime start;
  final DateTime end;

  factory HeartRateChartWindow.resolve({
    required DateTime startedAt,
    required DateTime now,
  }) {
    final elapsed = now.difference(startedAt);
    if (elapsed < span) {
      return HeartRateChartWindow(start: startedAt, end: startedAt.add(span));
    }

    final tail = Duration(
      microseconds: (span.inMicroseconds * (1 - liveFraction)).round(),
    );
    final head = span - tail;
    final jumps = (elapsed - span).inMicroseconds ~/ tail.inMicroseconds;
    final anchor = startedAt.add(span).add(tail * jumps);
    return HeartRateChartWindow(
      start: anchor.subtract(head),
      end: anchor.add(tail),
    );
  }

  double fraction(DateTime time) {
    final total = end.difference(start).inMicroseconds;
    if (total <= 0) {
      return 0;
    }
    return time.difference(start).inMicroseconds / total;
  }
}
