import 'package:fitness_challenge/app/app_audio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('decorative videos mix with other apps', () {
    expect(decorativeVideoOptions.mixWithOthers, isTrue);
    expect(
      decorativeVideoOptions.preventsDisplaySleepDuringVideoPlayback,
      isFalse,
    );
  });
}
