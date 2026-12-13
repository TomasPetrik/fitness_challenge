import 'dart:io';

import 'package:fitness_challenge/features/training_session/data/speed_fit_intro_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the Speed Fit intro is unseen until it is marked', () async {
    final directory = await Directory.systemTemp.createTemp('speed_fit_intro');
    addTearDown(() => directory.delete(recursive: true));
    final store = SpeedFitIntroStore(() async => directory);

    expect(await store.hasSeen(), isFalse);

    await store.markSeen();

    expect(await store.hasSeen(), isTrue);
    await store.markSeen();
    expect(await store.hasSeen(), isTrue);
  });
}
