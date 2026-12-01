import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('metric stays in kilograms and imperial converts', () {
    expect(BodyWeight.display(80, MeasurementSystem.metric), 80);
    expect(BodyWeight.display(80, MeasurementSystem.imperial), 176);
    expect(
      BodyWeight.kilograms(
        176,
        MeasurementSystem.imperial,
        minimumKg: 30,
        maximumKg: 250,
      ),
      80,
    );
    expect(
      BodyWeight.kilograms(
        20,
        MeasurementSystem.metric,
        minimumKg: 30,
        maximumKg: 250,
      ),
      isNull,
    );
  });

  test('a plain number keeps the chosen unit and a note stays as written', () {
    expect(BodyWeight.stamp('80', MeasurementSystem.metric), '80 kg');
    expect(BodyWeight.stamp('80', MeasurementSystem.imperial), '80 lb');
    expect(BodyWeight.stamp('BW+10', MeasurementSystem.metric), 'BW+10');
    expect(BodyWeight.stamp('80 kg', MeasurementSystem.imperial), '80 kg');
  });
}
