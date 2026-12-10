/// Individual Speed Fit, the for-time sprint on the course guide.
///
/// The phone is the start and the finish.
/// 1. Do 10 burpee presses (same as Gold standard move 6).
/// 2. Run 2 m to the bar and do 10 pull-ups with the whole body.
/// 3. Run 15 m and do 10 lunges with the barbell on the back.
/// 4. Run 2 m back to the phone and press stop. That time is the result.
///
/// On the map the phone sits 2 m under the burpees, the bar is 2 m above
/// them, and the lunges are 15 m off to the side.
abstract final class SpeedFitCourse {
  static const int reps = 10;
  static const int phoneToBurpeesMeters = 2;
  static const int burpeesToPullUpsMeters = 2;
  static const int pullUpsToLungesMeters = 15;
  static const int backToPhoneMeters = 2;
}
