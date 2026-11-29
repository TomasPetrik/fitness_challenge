import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdvancedTimerPage extends ConsumerWidget {
  const AdvancedTimerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(advancedTimerProvider);
    final notifier = ref.read(advancedTimerProvider.notifier);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Timer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          SegmentedButton<AdvancedTimerMode>(
            segments: const <ButtonSegment<AdvancedTimerMode>>[
              ButtonSegment(
                value: AdvancedTimerMode.interval,
                label: Text('Interval'),
              ),
              ButtonSegment(
                value: AdvancedTimerMode.countdown,
                label: Text('Countdown'),
              ),
              ButtonSegment(
                value: AdvancedTimerMode.stopwatch,
                label: Text('Stopwatch'),
              ),
            ],
            selected: <AdvancedTimerMode>{timer.mode},
            onSelectionChanged: timer.canEdit
                ? (Set<AdvancedTimerMode> selected) {
                    notifier.setMode(selected.first);
                  }
                : null,
          ),
          const SizedBox(height: 24),
          if (timer.mode == AdvancedTimerMode.interval) ...<Widget>[
            Text(
              'Total ${_clock(timer.sessionLength)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _SessionProgress(progress: timer.sessionProgress(now)),
            const SizedBox(height: 8),
          ],
          DecoratedBox(
            decoration: BoxDecoration(
              color: _phaseColor(timer),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: <Widget>[
                  Text(
                    _clock(timer.shown(now)),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  Text(_phaseLabel(timer), textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              FilledButton(
                onPressed: timer.running ? notifier.pause : notifier.start,
                child: Text(timer.running ? 'Pause' : 'Start'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => _confirmReset(context, ref),
                child: const Text('Reset'),
              ),
            ],
          ),
          if (timer.mode != AdvancedTimerMode.stopwatch) ...<Widget>[
            const SizedBox(height: 24),
            _SpanStepper(
              label: timer.mode == AdvancedTimerMode.countdown
                  ? 'Duration'
                  : 'Work',
              value: timer.work,
              enabled: timer.canEdit,
              onChanged: notifier.setWork,
            ),
          ],
          if (timer.mode == AdvancedTimerMode.countdown)
            _LeadStepper(
              seconds: timer.leadSeconds,
              enabled: timer.canEdit,
              onChanged: notifier.setLead,
            ),
          if (timer.mode == AdvancedTimerMode.interval) ...<Widget>[
            _SpanStepper(
              label: 'Rest',
              value: timer.rest,
              enabled: timer.canEdit,
              onChanged: notifier.setRest,
            ),
            _LeadStepper(
              seconds: timer.leadSeconds,
              enabled: timer.canEdit,
              onChanged: notifier.setLead,
            ),
            _RoundStepper(
              rounds: timer.rounds,
              enabled: timer.canEdit,
              onChanged: notifier.setRounds,
            ),
            const SizedBox(height: 8),
            const Text('Difficulty. A longer interval is harder.'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final level in AdvancedTimer.difficultyLadder)
                  ChoiceChip(
                    label: Text(_clock(level)),
                    selected: timer.work == level && timer.rest == level,
                    onSelected: timer.canEdit
                        ? (bool selected) {
                            if (selected) {
                              notifier.applyPreset(work: level, rest: level);
                            }
                          }
                        : null,
                  ),
              ],
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sound'),
            value: timer.sound,
            onChanged: notifier.setSound,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Vibration'),
            value: timer.vibrate,
            onChanged: notifier.setVibrate,
          ),
        ],
      ),
    );
  }
}

class _SessionProgress extends StatelessWidget {
  const _SessionProgress({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const ColoredBox(color: Color(0xFFBDBDBD)),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0, 1),
            child: const ColoredBox(color: Color(0xFF43A047)),
          ),
        ],
      ),
    );
  }
}

Color? _phaseColor(AdvancedTimer timer) {
  if (timer.segment == TimerSegment.work &&
      timer.mode != AdvancedTimerMode.stopwatch) {
    return const Color(0xFF66BB6A);
  }
  if (timer.segment == TimerSegment.rest) {
    return const Color(0xFFEF5350);
  }
  return null;
}

class _SpanStepper extends StatelessWidget {
  const _SpanStepper({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final Duration value;
  final bool enabled;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text('$label ${_clock(value)}')),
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

class _LeadStepper extends StatelessWidget {
  const _LeadStepper({
    required this.seconds,
    required this.enabled,
    required this.onChanged,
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

class _RoundStepper extends StatelessWidget {
  const _RoundStepper({
    required this.rounds,
    required this.enabled,
    required this.onChanged,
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

Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('End the timer?'),
        content: const Text('The current timer will stop and reset.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      );
    },
  );
  if ((confirmed ?? false) && context.mounted) {
    ref.read(advancedTimerProvider.notifier).reset();
  }
}

String _phaseLabel(AdvancedTimer timer) {
  return switch (timer.segment) {
    TimerSegment.ready => 'Ready',
    TimerSegment.intro => 'Get ready',
    TimerSegment.work when timer.mode == AdvancedTimerMode.countdown =>
      'Countdown',
    TimerSegment.work when timer.mode == AdvancedTimerMode.stopwatch =>
      'Running',
    TimerSegment.work => 'Work, round ${timer.round} of ${timer.rounds}',
    TimerSegment.rest => 'Rest, round ${timer.round} of ${timer.rounds}',
    TimerSegment.finished => 'Finished',
  };
}

String _clock(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  final hours = duration.inHours;
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}
