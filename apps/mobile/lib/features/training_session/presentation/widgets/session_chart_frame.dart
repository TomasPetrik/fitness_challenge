/// Shared size of the live heart chart and the finished chart that replaces it.
///
/// Stopping a sprint swaps one for the other. Matching these keeps the trace
/// from jumping.
abstract final class SessionChartFrame {
  static const double inset = 16;
  static const double stripHeight = 24;
  static const double stripGap = 12;
  static const double chartHeight = 160;
}
