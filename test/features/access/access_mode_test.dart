import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a forced premium opens the app and a forced free closes it', () {
    expect(historyIsVisible(AccessMode.premium), isTrue);
    expect(paywallIsShown(AccessMode.premium), isFalse);
    expect(historyIsVisible(AccessMode.free), isFalse);
    expect(paywallIsShown(AccessMode.free), isTrue);
  });

  test('a config without a force leaves the entitlement alone', () {
    expect(
      accessForceFromJson(<String, Object?>{'forced': false}),
      AccessForce.none,
    );
    expect(
      accessForceFromJson(<String, Object?>{'forced': true, 'mode': 'premium'}),
      AccessForce.premium,
    );
    expect(
      accessForceFromJson(<String, Object?>{'forced': true, 'mode': 'free'}),
      AccessForce.free,
    );
  });
}
