import 'dart:io';

import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sound stays on and vibration stays off until changed', () async {
    final directory = await Directory.systemTemp.createTemp('timer_cues');
    addTearDown(() => directory.delete(recursive: true));
    final store = TimerCuePreferenceStore(() async => directory);

    final fresh = await store.load();
    expect(fresh.sound, isTrue);
    expect(fresh.vibrate, isFalse);

    await store.save(
      const TimerCuePreferences(sound: false, vibrate: true, leadSeconds: 8),
    );
    final stored = await store.load();
    expect(stored.sound, isFalse);
    expect(stored.vibrate, isTrue);
    expect(stored.leadSeconds, 8);
  });
}
