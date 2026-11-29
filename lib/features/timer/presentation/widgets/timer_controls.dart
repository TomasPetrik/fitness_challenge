import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:flutter/material.dart';

class TimerSessionProgress extends StatelessWidget {
  const TimerSessionProgress({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ColoredBox(color: AppPalette.of(context).surfaceBright),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0, 1),
            child: ColoredBox(color: AppPalette.of(context).amber),
          ),
        ],
      ),
    );
  }
}

class TimerSpanStepper extends StatelessWidget {
  const TimerSpanStepper({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final String label;
  final Duration value;
  final bool enabled;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text('$label ${timerClock(value)}')),
        IconButton(
          onPressed: enabled
              ? () => onChanged(value - AdvancedTimer.step)
              : null,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          onPressed: enabled
              ? () => onChanged(value + AdvancedTimer.step)
              : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class TimerLeadStepper extends StatelessWidget {
  const TimerLeadStepper({
    required this.seconds,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final int seconds;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text('Start countdown $seconds s')),
        IconButton(
          onPressed: enabled ? () => onChanged(seconds - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          onPressed: enabled ? () => onChanged(seconds + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class TimerRoundStepper extends StatelessWidget {
  const TimerRoundStepper({
    required this.rounds,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final int rounds;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text('Rounds $rounds, usually 2–6')),
        IconButton(
          onPressed: enabled ? () => onChanged(rounds - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          onPressed: enabled ? () => onChanged(rounds + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class TimerCountStepper extends StatelessWidget {
  const TimerCountStepper({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final String label;
  final int value;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text('$label $value')),
        IconButton(
          onPressed: enabled ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          onPressed: enabled ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

Color? timerPhaseColor(AdvancedTimer timer, AppPalette palette) {
  if (timer.segment == TimerSegment.work &&
      timer.mode != AdvancedTimerMode.stopwatch) {
    return palette.amber;
  }
  if (timer.segment == TimerSegment.rest) {
    return palette.rest;
  }
  return null;
}

String timerPhaseLabel(AdvancedTimer timer) {
  return switch (timer.segment) {
    TimerSegment.ready => 'Ready',
    TimerSegment.intro => 'Get ready',
    TimerSegment.work when timer.mode == AdvancedTimerMode.countdown =>
      'Countdown',
    TimerSegment.work when timer.mode == AdvancedTimerMode.stopwatch =>
      'Running',
    TimerSegment.work when timer.mode == AdvancedTimerMode.emom =>
      'Exercise ${timer.exercise} of ${timer.exerciseCount}, '
          'EMOM ${timer.round} of ${timer.emomsPerExercise}',
    TimerSegment.work => 'Work, round ${timer.round} of ${timer.rounds}',
    TimerSegment.rest when timer.mode == AdvancedTimerMode.emom =>
      'Break after exercise ${timer.exercise}',
    TimerSegment.rest => 'Rest, round ${timer.round} of ${timer.rounds}',
    TimerSegment.finished => 'Finished',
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
