import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('premium closes history and shows the paywall', () {
    expect(historyIsVisible(AccessMode.free), isTrue);
    expect(paywallIsShown(AccessMode.free), isFalse);
    expect(historyIsVisible(accessModeFromJson(null)), isTrue);
    expect(historyIsVisible(AccessMode.premium), isFalse);
    expect(paywallIsShown(accessModeFromJson('premium')), isTrue);
  });
}
