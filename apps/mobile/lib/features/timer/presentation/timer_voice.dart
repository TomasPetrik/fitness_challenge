import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Plays the short timer cues bundled with the app.
final class TimerVoice {
  TimerVoice({String languageCode = 'en'})
    : _languageCode = _supportedCode(languageCode);

  static const _clipFiles = <String, String>{
    'one': 'one.wav',
    'two': 'two.wav',
    'three': 'three.wav',
    'four': 'four.wav',
    'five': 'five.wav',
    'six': 'six.wav',
    'seven': 'seven.wav',
    'eight': 'eight.wav',
    'nine': 'nine.wav',
    'ten': 'ten.wav',
    'go': 'go.wav',
    'sprint': 'sprint.wav',
    'easy': 'easy.wav',
    'cooldown': 'cooldown.wav',
    'relax': 'relax.wav',
    'half way': 'halfway.wav',
    'finish': 'finish.wav',
  };

  String _languageCode;
  final Map<String, AudioPool> _pools = <String, AudioPool>{};
  Future<void>? _ready;
  var _generation = 0;
  var _loadGeneration = 0;
  Future<void> Function()? _stopCurrent;
  Future<void>? _speakChain;

  static String _supportedCode(String code) {
    return resolveAppLocale(Locale(code)).languageCode;
  }

  /// Switches clip language. Reloads pools when the code changes.
  Future<void> setLanguage(String languageCode) async {
    final next = _supportedCode(languageCode);
    if (next == _languageCode && _pools.isNotEmpty) {
      return;
    }
    _languageCode = next;
    _loadGeneration++;
    await _disposePools();
  }

  /// Loads every clip once for the active language. Later calls return the same load.
  Future<void> prepare() async {
    if (_pools.isNotEmpty) {
      return;
    }
    while (_pools.isEmpty) {
      final pending = _ready;
      if (pending != null) {
        await pending;
        if (_pools.isNotEmpty) {
          return;
        }
      }
      final loadGeneration = ++_loadGeneration;
      final load = _load(loadGeneration);
      _ready = load;
      await load;
      if (_pools.isNotEmpty) {
        return;
      }
      // Failed or superseded by setLanguage. Retry only when a newer load was requested.
      if (loadGeneration == _loadGeneration) {
        return;
      }
    }
  }

  Map<String, String> _clipPaths() {
    return Map<String, String>.fromEntries(
      _clipFiles.entries.map((MapEntry<String, String> entry) {
        return MapEntry<String, String>(
          entry.key,
          'cues/$_languageCode/${entry.value}',
        );
      }),
    );
  }

  Future<void> _load(int loadGeneration) async {
    await _disposePools();
    if (loadGeneration != _loadGeneration) {
      return;
    }
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
        ).build(),
      );
    } on Object {
      // Cues still load; the OS may route audio without this session.
    }
    if (loadGeneration != _loadGeneration) {
      return;
    }
    final clips = _clipPaths();
    for (final MapEntry<String, String> entry in clips.entries) {
      if (loadGeneration != _loadGeneration) {
        return;
      }
      try {
        final pool = await AudioPool.createFromAsset(
          path: entry.value,
          maxPlayers: 2,
          playerMode: PlayerMode.lowLatency,
        );
        if (loadGeneration != _loadGeneration) {
          await pool.dispose();
          return;
        }
        _pools[entry.key] = pool;
      } on Object {
        // One bad clip must not discard the rest of the pool.
      }
    }
  }

  Future<void> speak(String phrase) async {
    final wait = _speakChain ?? Future<void>.value();
    final done = Completer<void>();
    _speakChain = done.future;
    await wait;
    try {
      await _speakNow(phrase);
    } finally {
      done.complete();
    }
  }

  Future<void> _speakNow(String phrase) async {
    final generation = ++_generation;
    await prepare();
    if (generation != _generation) {
      return;
    }
    final pool = _pools[phrase];
    if (pool == null) {
      return;
    }
    final previous = _stopCurrent;
    _stopCurrent = null;
    final stop = await pool.start();
    if (generation != _generation) {
      await stop();
      return;
    }
    _stopCurrent = stop;
    if (previous != null) {
      await previous();
    }
  }

  Future<void> stop() async {
    _generation++;
    final stop = _stopCurrent;
    _stopCurrent = null;
    if (stop != null) {
      await stop();
    }
  }

  Future<void> dispose() async {
    _loadGeneration++;
    await stop();
    await _disposePools();
    _ready = null;
    _speakChain = null;
  }

  Future<void> _disposePools() async {
    final pools = _pools.values.toList();
    _pools.clear();
    _ready = null;
    await Future.wait(pools.map((AudioPool pool) => pool.dispose()));
  }
}