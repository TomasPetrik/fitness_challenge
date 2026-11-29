import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks short timer cues. The engine is warmed before the first countdown
/// so the opening seconds are not spoken late and on top of each other.
final class TimerVoice {
  FlutterTts? _speech;
  Future<void>? _ready;
  var _token = 0;

  Future<void> prepare() {
    final pending = _ready;
    if (pending != null) {
      return pending;
    }
    final ready = _warmUp();
    _ready = ready;
    return ready.catchError((Object error, StackTrace stackTrace) {
      if (identical(_ready, ready)) {
        _ready = null;
      }
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<void> _warmUp() async {
    final speech = _speech ??= FlutterTts();
    await speech.awaitSpeakCompletion(true);
    await speech.setLanguage('en-US');
    await speech.setSpeechRate(0.5);
    await speech.setVolume(0);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await speech.setSharedInstance(true);
      await speech.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        <IosTextToSpeechAudioCategoryOptions>[
          IosTextToSpeechAudioCategoryOptions.duckOthers,
          IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
        ],
        IosTextToSpeechAudioMode.spokenAudio,
      );
    }
    try {
      await speech.speak('.').timeout(const Duration(seconds: 3));
    } on PlatformException {
      // A failed silent utterance still leaves the engine initialized.
    } on TimeoutException {
      // The engine was given time to start. The countdown must not wait longer.
    } finally {
      await speech.setVolume(1);
      await speech.awaitSpeakCompletion(false);
    }
  }

  Future<void> speak(String phrase) async {
    final token = ++_token;
    await prepare();
    if (token != _token) {
      return;
    }
    final speech = _speech;
    if (speech == null) {
      return;
    }
    await speech.stop();
    if (token != _token) {
      return;
    }
    await speech.speak(phrase);
  }

  Future<void> stop() async {
    _token++;
    await _speech?.stop();
  }
}
