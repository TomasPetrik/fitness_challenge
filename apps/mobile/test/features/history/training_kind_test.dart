import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sessionPath encodes enum name', () {
    expect(TrainingKind.strength.sessionPath, '/training/strength');
    expect(TrainingKind.lightCardio.sessionPath, '/training/lightCardio');
  });

  test('fromSessionRoute prefers path over missing extra', () {
    expect(
      TrainingKindLabel.fromSessionRoute(pathKind: 'strength'),
      TrainingKind.strength,
    );
  });

  test('fromSessionRoute uses extra when present', () {
    expect(
      TrainingKindLabel.fromSessionRoute(
        extra: TrainingKind.emom,
        pathKind: 'strength',
      ),
      TrainingKind.emom,
    );
  });
}