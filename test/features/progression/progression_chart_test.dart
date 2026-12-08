import 'package:fitness_challenge/features/progression/presentation/widgets/progression_chart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fewer than eight sessions keep a 12.5% step from the left edge', () {
    expect(progressionFraction(0, 1), 0);
    expect(progressionFraction(0, 3), 0);
    expect(progressionFraction(1, 3), 0.125);
    expect(progressionFraction(2, 3), 0.25);
    expect(progressionFraction(7, 8), 0.875);
  });

  test('more than eight sessions share the width evenly', () {
    expect(progressionFraction(0, 20), 0);
    expect(progressionFraction(1, 20), closeTo(1 / 19, 1e-9));
    expect(progressionFraction(19, 20), 1);
    expect(
      progressionFraction(5, 20) - progressionFraction(4, 20),
      closeTo(progressionFraction(1, 20) - progressionFraction(0, 20), 1e-9),
    );
  });
}
