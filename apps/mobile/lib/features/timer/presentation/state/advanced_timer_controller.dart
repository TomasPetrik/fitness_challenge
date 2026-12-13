import 'dart:async';

import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/features/backend/data/app_settings.dart';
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
  final List<TimedPiece> _effortPieces = <TimedPiece>[];
  var _cueChoiceMade = false;
  var _cueFileReady = false;
  var _cueFileSaved = false;
  TimerCuePreferences? _pendingCues;
  var _startToken = 0;

  @override
  AdvancedTimer build() {
    WidgetsBinding.instance.addObserver(this);
    ref.listen<Locale?>(localeProvider, (Locale? previous, Locale? next) {
      final code = resolveAppLocale(next).languageCode;
      unawaited(_voice.setLanguage(code).then((_) => _voice.prepare()));
    }, fireImmediately: true);
    ref.onDispose(() {
      _startToken++;
      _ticker?.cancel();
      unawaited(_voice.dispose());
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
      // The clips stay optional. The timer still runs without them.
    } on MissingPluginException {
      // The clips stay optional. The timer still runs without them.
    }
  }

  Future<void> _restoreCuePreferences() async {
    final store = ref.read(timerCuePreferenceStoreProvider);
    final saved = await store.hasSaved();
    final stored = await store.load();
    if (!ref.mounted || _cueChoiceMade) {
      _cueFileSaved = saved;
      _cueFileReady = true;
      return;
    }
    _cueFileSaved = saved;
    _cueFileReady = true;
    final TimerCuePreferences? pending = _pendingCues;
    if (!saved && pending != null) {
      _cueFileSaved = true;
      _applyCues(pending);
      await store.save(pending);
      return;
    }
    _applyCues(stored);
  }

  /// Applies timer switches that arrived from the server before this phone saved any.
  Future<void> adoptRemote(TimerCuePreferences preferences) async {
    _pendingCues = preferences;
    if (_cueChoiceMade || !_cueFileReady || _cueFileSaved) {
      return;
    }
    _cueFileSaved = true;
    _applyCues(preferences);
    await ref.read(timerCuePreferenceStoreProvider).save(preferences);
  }

  void _applyCues(TimerCuePreferences preferences) {
    state = state.copyWith(
      sound: preferences.sound,
      vibrate: preferences.vibrate,
      leadSeconds: preferences.leadSeconds,
    );
  }

  Future<void> _rememberCuePreferences() {
    return ref
        .read(timerCuePreferenceStoreProvider)
        .save(
          TimerCuePreferences(
            sound: state.sound,
            vibrate: state.vibrate,
            leadSeconds: state.leadSeconds,
          ),
        );
  }

  void _publishCues() {
    ref.read(appSettingsPublisherProvider)(
      AppSettings(
        sound: state.sound,
        vibrate: state.vibrate,
        leadSeconds: state.leadSeconds,
      ),
    );
  }

  @override
  bool updateShouldNotify(AdvancedTimer previous, AdvancedTimer next) {
    return previous.mode != next.mode ||
        previous.work != next.work ||
        previous.rest != next.rest ||
        previous.rounds != next.rounds ||
        previous.restAfterLast != next.restAfterLast ||
        previous.restFirst != next.restFirst ||
        previous.sprintCues != next.sprintCues ||
        previous.tempoCues != next.tempoCues ||
        previous.cooldown != next.cooldown ||
        previous.effortCooldown != next.effortCooldown ||
        previous.exerciseCount != next.exerciseCount ||
        previous.emomsPerExercise != next.emomsPerExercise ||
        !_sameCounts(previous.emomCounts, next.emomCounts) ||
        previous.exercise != next.exercise ||
        previous.exerciseBreak != next.exerciseBreak ||
        previous.leadSeconds != next.leadSeconds ||
        previous.round != next.round ||
        previous.segment != next.segment ||
        previous.running != next.running ||
        previous.segmentEndsAt != next.segmentEndsAt ||
        previous.held != next.held ||
        previous.elapsed != next.elapsed ||
        previous.runningSince != next.runningSince ||
        previous.sound != next.sound ||
        previous.vibrate != next.vibrate;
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

  void setEffortCooldown(bool enabled) {
    if (!state.canEdit || state.effortCooldown == enabled) {
      return;
    }
    state = state.copyWith(effortCooldown: enabled);
  }

  void setLead(int seconds) {
    _cueChoiceMade = true;
    _cueFileSaved = true;
    _cueFileReady = true;
    state = state.changeLead(seconds);
    unawaited(_rememberCuePreferences());
    _publishCues();
  }

  void setExerciseCount(int count) {
    state = state.changeExerciseCount(count);
  }

  void setEmomsPerExercise(int count) {
    state = state.changeEmomsPerExercise(count);
  }

  void applyStrengthPlan({
    required int sets,
    required Duration setLength,
    required Duration setRest,
    required Duration exerciseRest,
  }) {
    state = state.applyStrengthPlan(
      sets: sets,
      setLength: setLength,
      setRest: setRest,
      exerciseRest: exerciseRest,
    );
  }

  void applyEmomPlan({
    required List<int> counts,
    required Duration exerciseBreak,
  }) {
    state = state.applyEmomPlan(counts: counts, exerciseBreak: exerciseBreak);
  }

  void setExerciseBreak(Duration breakLength) {
    state = state.changeExerciseBreak(breakLength);
  }

  void applyCardioPlan({
    required Duration work,
    required Duration rest,
    required int rounds,
    bool sprint = false,
    bool tempo = false,
  }) {
    state = state.applyCardioPlan(
      work: work,
      rest: rest,
      rounds: rounds,
      sprint: sprint,
      tempo: tempo,
    );
  }

  void clearCardioMarks() {
    state = state.withoutCardioMarks();
  }

  void applyPreset({required Duration work, required Duration rest}) {
    state = state.applyPreset(work: work, rest: rest);
  }

  void setSound(bool enabled) {
    if (state.sound == enabled) {
      return;
    }
    _cueChoiceMade = true;
    _cueFileSaved = true;
    _cueFileReady = true;
    state = state.toggleSound();
    unawaited(_rememberCuePreferences());
    _publishCues();
  }

  void setVibrate(bool enabled) {
    if (state.vibrate == enabled) {
      return;
    }
    _cueChoiceMade = true;
    _cueFileSaved = true;
    _cueFileReady = true;
    state = state.toggleVibrate();
    unawaited(_rememberCuePreferences());
    _publishCues();
  }

  void start({bool immediate = false, bool countIn = true}) {
    final token = ++_startToken;
    if (immediate) {
      _begin(token, countIn: countIn);
      return;
    }
    unawaited(_startWhenReady(token, countIn: countIn));
  }

  Future<void> _startWhenReady(int token, {required bool countIn}) async {
    if (state.sound) {
      try {
        await _voice.prepare();
      } on PlatformException {
        // The countdown still starts when the clips cannot load.
      } on MissingPluginException {
        // The countdown still starts when the clips cannot load.
      }
    }
    _begin(token, countIn: countIn);
  }

  /// Stretches closed since the last [reset].
  List<TimedPiece> effortPieces() {
    return List<TimedPiece>.unmodifiable(_effortPieces);
  }

  void _keepPieces(TimerStep step) {
    if (step.pieces.isEmpty) {
      return;
    }
    _effortPieces.addAll(step.pieces);
  }

  void _begin(int token, {required bool countIn}) {
    if (!ref.mounted || token != _startToken || state.running) {
      return;
    }
    final step = state.start(DateTime.now(), countIn: countIn);
    _keepPieces(step);
    state = step.timer;
    _speak(step.phrases);
    _scheduleNextWake();
    _syncRuntime();
  }

  void pause() {
    _startToken++;
    final TimerStep step = state.pause(DateTime.now());
    _keepPieces(step);
    state = step.timer;
    _ticker?.cancel();
    _ticker = null;
    unawaited(_voice.stop());
    _syncRuntime();
  }

  void completeStrengthSet() {
    _apply(state.completeStrengthSet(DateTime.now()));
  }

  void skipStrengthRest() {
    _apply(state.skipStrengthRest(DateTime.now()));
  }

  void _apply(TimerStep step) {
    _keepPieces(step);
    state = step.timer;
    _speak(step.phrases);
    if (!state.running) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      _scheduleNextWake();
    }
    _syncRuntime();
  }

  void reset() {
    _startToken++;
    _effortPieces.clear();
    _ticker?.cancel();
    _ticker = null;
    unawaited(_voice.stop());
    state = state.reset();
    _syncRuntime();
  }

  void tick(DateTime now) {
    final step = state.tick(now);
    _keepPieces(step);
    final next = step.timer;
    if (!identical(next, state)) {
      state = next;
    }
    _speak(step.phrases);
    if (!state.running) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      _scheduleNextWake();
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

  void _scheduleNextWake() {
    _ticker?.cancel();
    _ticker = null;
    if (!state.running || state.strengthSetOpen) {
      return;
    }
    final endsAt = state.segmentEndsAt;
    if ((state.mode == AdvancedTimerMode.stopwatch &&
            state.segment != TimerSegment.intro) ||
        endsAt == null) {
      _ticker = Timer(const Duration(seconds: 1), () => tick(DateTime.now()));
      return;
    }
    final now = DateTime.now();
    var delay = AdvancedTimer.delayUntilNextSecond(now, endsAt);
    final halfway = _halfwayIn(now);
    if (halfway != null && halfway < delay) {
      delay = halfway.isNegative ? Duration.zero : halfway;
    }
    if (delay <= Duration.zero) {
      delay = const Duration(milliseconds: 200);
    }
    _ticker = Timer(delay, () => tick(DateTime.now()));
  }

  /// Interval sessions say "half way" in the middle of the work, not on a
  /// whole second when the length is odd.
  Duration? _halfwayIn(DateTime now) {
    if (state.sprintCues ||
        state.tempoCues ||
        state.mode == AdvancedTimerMode.emom ||
        state.mode == AdvancedTimerMode.strength ||
        state.segment != TimerSegment.work ||
        state.spokenCues.any((String id) => id.startsWith('half-'))) {
      return null;
    }
    final half = Duration(microseconds: state.work.inMicroseconds ~/ 2);
    final left = state.display(now);
    if (left <= half) {
      return Duration.zero;
    }
    return left - half;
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

bool _sameCounts(List<int> left, List<int> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var index = 0; index < left.length; index++) {
    if (left[index] != right[index]) {
      return false;
    }
  }
  return true;
}
