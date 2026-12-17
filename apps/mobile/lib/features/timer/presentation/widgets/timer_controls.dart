import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/l10n/l10n.dart';

String timerPhaseLabel(AppLocalizations l10n, AdvancedTimer timer) {
  return switch (timer.segment) {
    TimerSegment.ready => l10n.phaseReady,
    TimerSegment.intro => l10n.phaseGetReady,
    TimerSegment.work when timer.mode == AdvancedTimerMode.countdown =>
      l10n.modeCountdown,
    TimerSegment.work when timer.mode == AdvancedTimerMode.stopwatch =>
      l10n.phaseRunning,
    TimerSegment.work when timer.mode == AdvancedTimerMode.emom =>
      l10n.phaseEmomWork(
        timer.exercise,
        timer.exerciseCount,
        timer.round,
        timer.emomsPerExercise,
      ),
    TimerSegment.work => l10n.phaseWorkRound(timer.round, timer.rounds),
    TimerSegment.rest when timer.mode == AdvancedTimerMode.emom =>
      l10n.phaseEmomRest(timer.exercise),
    TimerSegment.rest => l10n.phaseRestRound(timer.round, timer.rounds),
    TimerSegment.finished => l10n.phaseFinished,
  };
}

String timerClock(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final hours = duration.inHours;
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}
