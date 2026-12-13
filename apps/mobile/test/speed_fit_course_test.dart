import 'package:fitness_challenge/features/training_session/domain/speed_fit_course.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Speed Fit is ten reps on the guide course', () {
    expect(SpeedFitCourse.reps, 10);
    expect(SpeedFitCourse.phoneToBurpeesMeters, 2);
    expect(SpeedFitCourse.burpeesToPullUpsMeters, 2);
    expect(SpeedFitCourse.pullUpsToLungesMeters, 15);
    expect(SpeedFitCourse.backToPhoneMeters, 2);
  });
}
