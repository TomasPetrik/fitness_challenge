import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks short timer cues. The engine is warmed and left idle before the
/// first word, because stopping it in the same moment clips the opening sound.
final class TimerVoice {
  FlutterTts? _speech;
  Future<void>? _ready;
  var _token = 0;
  var _speaking = false;
  DateTime? _settledAt;

  /// Waits until a silent utterance has finished and the speaker has settled.
  /// A countdown that starts in that moment no longer clips its first word.
  Future<void> prime() async {
    await prepare();
    final settledAt = _settledAt;
    if (settledAt != null &&
        DateTime.now().difference(settledAt) < const Duration(seconds: 2)) {
      return;
    }
    final speech = _speech;
    if (speech == null) {
      return;
    }
    await speech.setVolume(0);
    try {
      await speech.speak(' ').timeout(const Duration(seconds: 2));
    } on PlatformException {
      // The engine is already initialized. The countdown can still start.
    } on TimeoutException {
      // The engine was given time to start. The countdown must not wait longer.
    }
    await speech.stop();
    await speech.setVolume(1);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _speaking = false;
    _settledAt = DateTime.now();
  }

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
    await speech.setLanguage('en-US');
    await speech.setSpeechRate(0.5);
    await speech.setVolume(0);
    try {
      await speech.speak(' ').timeout(const Duration(seconds: 3));
    } on PlatformException {
      // A failed silent utterance still leaves the engine initialized.
    } on TimeoutException {
      // The engine was given time to start. The countdown must not wait longer.
    }
    await speech.stop();
    await speech.setVolume(1);
    // The speaker needs a moment after the silent utterance before a real word.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _speaking = false;
    _settledAt = DateTime.now();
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
    if (_speaking) {
      await speech.stop();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (token != _token) {
        return;
      }
    }
    _speaking = true;
    try {
      await speech.speak(phrase);
    } finally {
      if (token == _token) {
        _speaking = false;
      }
    }
  }

  Future<void> stop() async {
    _token++;
    _speaking = false;
    await _speech?.stop();
  }
}
