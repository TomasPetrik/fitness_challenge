import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/wall_clock.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdvancedTimerPage extends ConsumerWidget {
  const AdvancedTimerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(advancedTimerProvider);
    final notifier = ref.read(advancedTimerProvider.notifier);
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(darkTitle: l10n.appBarActiveTraining),
      body: ListView(
        padding: glassContentPadding(context, const EdgeInsets.all(16)),
        children: <Widget>[
          SegmentedButton<AdvancedTimerMode>(
            segments: <ButtonSegment<AdvancedTimerMode>>[
              ButtonSegment(
                value: AdvancedTimerMode.interval,
                label: Text(l10n.modeInterval),
              ),
              ButtonSegment(
                value: AdvancedTimerMode.countdown,
                label: Text(l10n.modeCountdown),
              ),
              ButtonSegment(
                value: AdvancedTimerMode.stopwatch,
                label: Text(l10n.modeStopwatch),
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
              l10n.totalDuration(timerClock(timer.sessionLength)),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            WallClock(
              active: timer.followsWallClock,
              builder: (BuildContext context, DateTime now) {
                return TimerSessionProgress(
                  progress: timer.sessionProgress(now),
                );
              },
            ),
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
                      WallClock(
                        active: timer.followsWallClock,
                        builder: (BuildContext context, DateTime now) {
                          return Text(
                            timerClock(timer.shown(now)),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(color: palette.onPhase(phase)),
                          );
                        },
                      ),
                      Text(
                        timerPhaseLabel(l10n, timer),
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
                child: Text(timer.running ? l10n.pause : l10n.start),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => _confirmReset(context, ref),
                child: Text(l10n.stop),
              ),
            ],
          ),
          if (timer.mode == AdvancedTimerMode.interval ||
              timer.mode == AdvancedTimerMode.countdown) ...<Widget>[
            const SizedBox(height: 24),
            TimerSpanStepper(
              label: timer.mode == AdvancedTimerMode.countdown
                  ? l10n.durationLabel
                  : l10n.work,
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
              label: l10n.rest,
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
            Text(l10n.difficultyHint),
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
              label: l10n.exercises,
              value: timer.exerciseCount,
              enabled: timer.canEdit,
              onChanged: notifier.setExerciseCount,
            ),
            TimerCountStepper(
              label: l10n.emomsEach,
              value: timer.emomsPerExercise,
              enabled: timer.canEdit,
              onChanged: notifier.setEmomsPerExercise,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.breakBetweenExercises),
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
                label: l10n.breakLabel,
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
      final l10n = context.l10n;
      return AlertDialog(
        title: Text(l10n.endTimerTitle),
        content: Text(l10n.endTimerBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.stop),
          ),
        ],
      );
    },
  );
  if ((confirmed ?? false) && context.mounted) {
    ref.read(advancedTimerProvider.notifier).reset();
  }
}
