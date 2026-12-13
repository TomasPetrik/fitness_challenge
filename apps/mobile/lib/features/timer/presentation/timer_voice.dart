import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Plays the short timer cues bundled with the app.
final class TimerVoice {
  static const _clips = <String, String>{
    'one': 'cues/one.wav',
    'two': 'cues/two.wav',
    'three': 'cues/three.wav',
    'four': 'cues/four.wav',
    'five': 'cues/five.wav',
    'six': 'cues/six.wav',
    'seven': 'cues/seven.wav',
    'eight': 'cues/eight.wav',
    'nine': 'cues/nine.wav',
    'ten': 'cues/ten.wav',
    'go': 'cues/go.wav',
    'sprint': 'cues/sprint.wav',
    'easy': 'cues/easy.wav',
    'cooldown': 'cues/cooldown.wav',
    'relax': 'cues/relax.wav',
    'half way': 'cues/halfway.wav',
    'finish': 'cues/finish.wav',
  };

  final Map<String, AudioPool> _pools = <String, AudioPool>{};
  Future<void>? _ready;
  var _generation = 0;
  Future<void> Function()? _stopCurrent;

  /// Loads every clip once. Later calls return the same load.
  Future<void> prepare() {
    final pending = _ready;
    if (pending != null) {
      return pending;
    }
    final ready = _load();
    _ready = ready;
    return ready;
  }

  Future<void> _load() async {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
        ).build(),
      );
      final loaded = await Future.wait(
        _clips.entries.map((MapEntry<String, String> entry) async {
          final pool = await AudioPool.createFromAsset(
            path: entry.value,
            maxPlayers: 2,
            playerMode: PlayerMode.lowLatency,
          );
          return MapEntry<String, AudioPool>(entry.key, pool);
        }),
      );
      _pools.addAll(Map<String, AudioPool>.fromEntries(loaded));
    } on Object {
      // A missing clip or a player that failed to open stays silent.
      // The clock still runs.
      _pools.clear();
    }
  }

  Future<void> speak(String phrase) async {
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
    await stop();
    final pools = _pools.values.toList();
    _pools.clear();
    _ready = null;
    await Future.wait(pools.map((AudioPool pool) => pool.dispose()));
  }
}
