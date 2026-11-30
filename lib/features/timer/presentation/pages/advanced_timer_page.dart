import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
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
      extendBodyBehindAppBar: true,
      appBar: const GlassAppBar.page(darkTitle: 'Aktívny tréning'),
      body: ListView(
        padding: glassContentPadding(context, const EdgeInsets.all(16)),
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
              ButtonSegment(value: AdvancedTimerMode.emom, label: Text('EMOM')),
            ],
            selected: <AdvancedTimerMode>{timer.mode},
            onSelectionChanged: timer.canEdit
                ? (Set<AdvancedTimerMode> selected) {
                    notifier.setMode(selected.first);
                  }
                : null,
          ),
          const SizedBox(height: 24),
          if (timer.mode == AdvancedTimerMode.interval ||
              timer.mode == AdvancedTimerMode.emom) ...<Widget>[
            Text(
              'Total ${timerClock(timer.sessionLength)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TimerSessionProgress(progress: timer.sessionProgress(now)),
            const SizedBox(height: 8),
          ],
          Builder(
            builder: (BuildContext context) {
              final palette = AppPalette.of(context);
              final phase = timerPhaseColor(timer, palette);
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: phase ?? palette.surfaceLow,
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  border: Border.all(color: palette.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: <Widget>[
                      Text(
                        timerClock(timer.shown(now)),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(color: palette.onPhase(phase)),
                      ),
                      Text(
                        timerPhaseLabel(timer),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: palette.onPhase(phase),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
          if (timer.mode == AdvancedTimerMode.interval ||
              timer.mode == AdvancedTimerMode.countdown) ...<Widget>[
            const SizedBox(height: 24),
            TimerSpanStepper(
              label: timer.mode == AdvancedTimerMode.countdown
                  ? 'Duration'
                  : 'Work',
              value: timer.work,
              enabled: timer.canEdit,
              onChanged: notifier.setWork,
            ),
          ],
          if (timer.mode == AdvancedTimerMode.countdown)
            TimerLeadStepper(
              seconds: timer.leadSeconds,
              enabled: timer.canEdit,
              onChanged: notifier.setLead,
            ),
          if (timer.mode == AdvancedTimerMode.interval) ...<Widget>[
            TimerSpanStepper(
              label: 'Rest',
              value: timer.rest,
              enabled: timer.canEdit,
              onChanged: notifier.setRest,
            ),
            TimerLeadStepper(
              seconds: timer.leadSeconds,
              enabled: timer.canEdit,
              onChanged: notifier.setLead,
            ),
            TimerRoundStepper(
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
                    label: Text(timerClock(level)),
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
          if (timer.mode == AdvancedTimerMode.emom) ...<Widget>[
            const SizedBox(height: 24),
            TimerCountStepper(
              label: 'Exercises',
              value: timer.exerciseCount,
              enabled: timer.canEdit,
              onChanged: notifier.setExerciseCount,
            ),
            TimerCountStepper(
              label: 'EMOMs each',
              value: timer.emomsPerExercise,
              enabled: timer.canEdit,
              onChanged: notifier.setEmomsPerExercise,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Break between exercises'),
              value: timer.exerciseBreak > Duration.zero,
              onChanged: timer.canEdit
                  ? (bool enabled) {
                      notifier.setExerciseBreak(
                        enabled ? const Duration(seconds: 15) : Duration.zero,
                      );
                    }
                  : null,
            ),
            if (timer.exerciseBreak > Duration.zero)
              TimerSpanStepper(
                label: 'Break',
                value: timer.exerciseBreak,
                enabled: timer.canEdit,
                onChanged: notifier.setExerciseBreak,
              ),
          ],
        ],
      ),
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
