import 'dart:async';

import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/data/training_runtime.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/timer_voice.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final timerCuePreferenceStoreProvider = Provider<TimerCuePreferenceStore>((
  Ref ref,
) {
  return TimerCuePreferenceStore(getApplicationDocumentsDirectory);
});

final advancedTimerProvider =
    NotifierProvider<AdvancedTimerController, AdvancedTimer>(
      AdvancedTimerController.new,
    );

class AdvancedTimerController extends Notifier<AdvancedTimer>
    with WidgetsBindingObserver {
  Timer? _ticker;
  final TimerVoice _voice = TimerVoice();
  var _cueChoiceMade = false;
  var _startToken = 0;

  @override
  AdvancedTimer build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      _startToken++;
      _ticker?.cancel();
      unawaited(_voice.stop());
      WidgetsBinding.instance.removeObserver(this);
    });
    unawaited(_warmVoice());
    unawaited(_restoreCuePreferences());
    return const AdvancedTimer();
  }

  Future<void> _warmVoice() async {
    try {
      await _voice.prepare();
    } on PlatformException {
      // Speech stays optional. The timer still runs without it.
    } on MissingPluginException {
      // Speech stays optional. The timer still runs without it.
    }
  }

  Future<void> _restoreCuePreferences() async {
    final stored = await ref.read(timerCuePreferenceStoreProvider).load();
    if (!ref.mounted || _cueChoiceMade) {
      return;
    }
    state = state.copyWith(sound: stored.sound, vibrate: stored.vibrate);
  }

  Future<void> _rememberCuePreferences() {
    return ref
        .read(timerCuePreferenceStoreProvider)
        .save(TimerCuePreferences(sound: state.sound, vibrate: state.vibrate));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      tick(DateTime.now());
    }
  }

  void setMode(AdvancedTimerMode mode) {
    state = state.changeMode(mode);
  }

  void setWork(Duration work) {
    state = state.changeWork(work);
  }

  void setRest(Duration rest) {
    state = state.changeRest(rest);
  }

  void setRounds(int rounds) {
    state = state.changeRounds(rounds);
  }

  void setLead(int seconds) {
    state = state.changeLead(seconds);
  }

  void setExerciseCount(int count) {
    state = state.changeExerciseCount(count);
  }

  void setEmomsPerExercise(int count) {
    state = state.changeEmomsPerExercise(count);
  }

  void setExerciseBreak(Duration breakLength) {
    state = state.changeExerciseBreak(breakLength);
  }

  void applyPreset({required Duration work, required Duration rest}) {
    state = state.applyPreset(work: work, rest: rest);
  }

  void setSound(bool enabled) {
    if (state.sound == enabled) {
      return;
    }
    _cueChoiceMade = true;
    state = state.toggleSound();
    unawaited(_rememberCuePreferences());
  }

  void setVibrate(bool enabled) {
    if (state.vibrate == enabled) {
      return;
    }
    _cueChoiceMade = true;
    state = state.toggleVibrate();
    unawaited(_rememberCuePreferences());
  }

  void start({bool immediate = false}) {
    final token = ++_startToken;
    if (immediate) {
      _begin(token);
      return;
    }
    unawaited(_startWhenReady(token));
  }

  Future<void> _startWhenReady(int token) async {
    if (state.sound) {
      try {
        await _voice.prime();
      } on PlatformException {
        // The countdown still starts when speech cannot warm up.
      } on MissingPluginException {
        // The countdown still starts when speech cannot warm up.
      }
    }
    _begin(token);
  }

  void _begin(int token) {
    if (!ref.mounted || token != _startToken || state.running) {
      return;
    }
    final step = state.start(DateTime.now());
    state = step.timer;
    _speak(step.phrases);
    _ensureTicker();
    _syncRuntime();
  }

  void pause() {
    _startToken++;
    state = state.pause(DateTime.now()).timer;
    _ticker?.cancel();
    _ticker = null;
    unawaited(_voice.stop());
    _syncRuntime();
  }

  void reset() {
    _startToken++;
    _ticker?.cancel();
    _ticker = null;
    unawaited(_voice.stop());
    state = state.reset();
    _syncRuntime();
  }

  void tick(DateTime now) {
    final step = state.tick(now);
    final next = step.timer;
    if (!state.running && identical(next, state)) {
      return;
    }
    state = identical(next, state) ? state.copyWith() : next;
    _speak(step.phrases);
    if (!state.running) {
      _ticker?.cancel();
      _ticker = null;
    }
    _syncRuntime();
  }

  void _syncRuntime() {
    if (!state.running) {
      unawaited(TrainingRuntime.instance.stop());
      return;
    }
    final now = DateTime.now();
    final phase = timerPhaseLabel(
      localizationsFor(ref.read(localeProvider)),
      state,
    );
    unawaited(
      TrainingRuntime.instance.show(
        title: phase,
        body: '$phase · ${timerClock(state.shown(now))}',
        time: timerClock(state.shown(now)),
      ),
    );
  }

  void _ensureTicker() {
    if (!state.running || _ticker != null) {
      return;
    }
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (Timer timer) {
      tick(DateTime.now());
    });
  }

  void _speak(List<String> phrases) {
    if (phrases.isEmpty) {
      return;
    }
    if (state.sound) {
      for (final phrase in phrases) {
        unawaited(_voice.speak(phrase));
      }
    }
    if (state.vibrate) {
      unawaited(HapticFeedback.heavyImpact());
    }
  }
}
