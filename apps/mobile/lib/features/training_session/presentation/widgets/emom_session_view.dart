import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_display.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/chroma_key_video.dart';
import 'package:fitness_challenge/features/standards/presentation/exercise_figure.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_text.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/cardio_modality_name.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/session_chart_frame.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/session_dial_face.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/strength_warmup_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Live session screen for EMOM, the standards, cardio, and strength.
///
/// The dial, heart readout, exercise figure, and pulse chart stay put.
/// [kind] changes the lines under the clock.
class EmomSessionView extends ConsumerWidget {
  const EmomSessionView({
    required this.timer,
    this.plan,
    this.standardMoves = const <StandardMove>[],
    this.strengthPlan,
    this.cardioModality,
    this.kind = TrainingKind.emom,
    this.target,
    required this.heart,
    required this.onStartOrPause,
    required this.onReset,
    this.onDoneSet,
    this.onSkipRest,
    this.strengthLoadKg,
    this.warmupMove,
    this.warmupPlannedKg,
    this.onWarmupPlannedKg,
    this.onCloseWarmup,
    required this.chartFrom,
    super.key,
  });

  final AdvancedTimer timer;
  final EmomPlan? plan;

  /// Exercise of each round when a standard is shortened. Empty means all six.
  final List<StandardMove> standardMoves;
  final StrengthPlan? strengthPlan;
  final CardioModality? cardioModality;
  final TrainingKind kind;

  /// Time the athlete set for light cardio. Shown beside the ring.
  final Duration? target;
  final HeartRateMonitorState heart;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;

  /// Ends the open strength set and starts the rest countdown.
  final VoidCallback? onDoneSet;

  /// Leaves the strength rest before the countdown finishes.
  final VoidCallback? onSkipRest;

  /// Planned load of the strength lift now on. Null when it is not known.
  final double? strengthLoadKg;

  /// Warmup card drawn over the heart-rate chart. Null hides it.
  final StandardMove? warmupMove;
  final double? warmupPlannedKg;
  final ValueChanged<double>? onWarmupPlannedKg;
  final VoidCallback? onCloseWarmup;

  /// Heart-rate samples before this instant belong to an earlier session.
  final DateTime chartFrom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resting = timer.segment == TimerSegment.rest;
    return ColoredBox(
      color: AppPalette.of(context).canvas,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: Column(
          children: <Widget>[
            Expanded(
              child: resting
                  ? _RestPhase(
                      timer: timer,
                      plan: plan,
                      standardMoves: standardMoves,
                      strengthPlan: strengthPlan,
                      kind: kind,
                      target: target,
                      heart: heart,
                      chartFrom: chartFrom,
                      onStartOrPause: onStartOrPause,
                      onReset: onReset,
                      onSkipRest: onSkipRest,
                      warmupMove: warmupMove,
                      warmupPlannedKg: warmupPlannedKg,
                      onWarmupPlannedKg: onWarmupPlannedKg,
                      onCloseWarmup: onCloseWarmup,
                    )
                  : _WorkPhase(
                      timer: timer,
                      plan: plan,
                      standardMoves: standardMoves,
                      strengthPlan: strengthPlan,
                      strengthLoadKg: strengthLoadKg,
                      cardioModality: cardioModality,
                      kind: kind,
                      target: target,
                      heart: heart,
                      chartFrom: chartFrom,
                      onStartOrPause: onStartOrPause,
                      onReset: onReset,
                      onDoneSet: onDoneSet,
                      warmupMove: warmupMove,
                      warmupPlannedKg: warmupPlannedKg,
                      onWarmupPlannedKg: onWarmupPlannedKg,
                      onCloseWarmup: onCloseWarmup,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkPhase extends ConsumerWidget {
  const _WorkPhase({
    required this.timer,
    required this.plan,
    required this.standardMoves,
    required this.strengthPlan,
    required this.strengthLoadKg,
    required this.cardioModality,
    required this.kind,
    required this.target,
    required this.heart,
    required this.chartFrom,
    required this.onStartOrPause,
    required this.onReset,
    required this.onDoneSet,
    required this.warmupMove,
    required this.warmupPlannedKg,
    required this.onWarmupPlannedKg,
    required this.onCloseWarmup,
  });

  final AdvancedTimer timer;
  final EmomPlan? plan;
  final List<StandardMove> standardMoves;
  final StrengthPlan? strengthPlan;
  final double? strengthLoadKg;
  final CardioModality? cardioModality;
  final TrainingKind kind;
  final Duration? target;
  final HeartRateMonitorState heart;
  final DateTime chartFrom;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;
  final VoidCallback? onDoneSet;
  final StandardMove? warmupMove;
  final double? warmupPlannedKg;
  final ValueChanged<double>? onWarmupPlannedKg;
  final VoidCallback? onCloseWarmup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(heartRateZonesProvider);
    final double loadKg = strengthLoadKg ?? 0;
    final int? repetitions = plan?.repetitionsAt(timer.exercise);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: <Widget>[
        Center(
          child: SessionTelemetryChip(
            deviceName: heart.telemetryLinked
                ? heart.telemetryDevice?.name
                : null,
            linked: heart.telemetryLinked,
            onTap: heart.telemetryLinked
                ? null
                : () => context.push('/heart-rate/devices'),
          ),
        ),
        const SizedBox(height: 8),
        _PhaseDial(
          timer: timer,
          color: _timerPhaseColor(AppPalette.of(context), timer),
          content: _workContent(
            context,
            timer,
            plan,
            standardMoves,
            strengthPlan,
            cardioModality,
            kind,
            strengthLoad: loadKg > 0
                ? _strengthLoad(
                    context.l10n,
                    ref.watch(measurementSystemProvider),
                    strengthPlan?.moveAt(timer.exercise),
                    loadKg,
                  )
                : null,
          ),
          running: timer.running,
          idlePrompt: kind == TrainingKind.cardio && timer.canEdit,
          idleLabel: context.l10n.start.toUpperCase(),
          onStartOrPause: onStartOrPause,
          onReset: onReset,
          primaryLabel: _strengthDoneLabel(context, timer, onDoneSet),
          onPrimary: onDoneSet,
          hidePrimary:
              onDoneSet != null && timer.segment == TimerSegment.finished,
          showClock: kind != TrainingKind.strength,
          aside: SessionHeartReadout(
            heart: heart,
            zones: zones,
            chartFrom: chartFrom,
            numberSize: 32 * dialScale(_ringWidth(context)),
          ),
          athlete: _dialFigureMove(
            timer,
            kind,
            plan,
            standardMoves,
            strengthPlan,
          ),
          athleteColor: _exerciseFigureColor,
          mark: _dialMark(context, timer, kind, target),
          lowerMark: repetitions == null
              ? null
              : (label: context.l10n.repetitions, value: '$repetitions'),
        ),
        const SizedBox(height: 16),
        _HeartChart(
          heart: heart,
          zones: zones,
          chartFrom: chartFrom,
          warmupMove: warmupMove,
          warmupPlannedKg: warmupPlannedKg,
          onWarmupPlannedKg: onWarmupPlannedKg,
          onCloseWarmup: onCloseWarmup,
        ),
      ],
    );
  }
}

DialContent _workContent(
  BuildContext context,
  AdvancedTimer timer,
  EmomPlan? plan,
  List<StandardMove> standardMoves,
  StrengthPlan? strengthPlan,
  CardioModality? cardioModality,
  TrainingKind kind, {
  String? strengthLoad,
}) {
  final AppLocalizations l10n = context.l10n;
  final AppPalette palette = AppPalette.of(context);
  final Color accent = _timerPhaseColor(palette, timer);
  DialContent only(String text) =>
      DialContent(label: DialLabel(text.toUpperCase(), accent));
  return switch (timer.segment) {
    TimerSegment.intro => only(l10n.preparation),
    TimerSegment.finished => only(l10n.phaseFinished),
    _ when kind == TrainingKind.cardio && timer.sprintCues => only(
      l10n.cardioSprint,
    ),
    _ when kind == TrainingKind.cardio && timer.tempoCues => only(
      l10n.cardioSteady,
    ),
    _ when kind == TrainingKind.lightCardio => only(l10n.cardioEasyPace),
    _ => DialContent(
      above: kind == TrainingKind.strength
          ? DialLabel(strengthLoad ?? l10n.strengthSetNow.toUpperCase(), accent)
          : null,
      label: DialLabel(
        _activeLine(
          context,
          timer,
          plan,
          standardMoves,
          strengthPlan,
          cardioModality,
          kind,
        ),
        kind == TrainingKind.strength ? _dialNameInk(palette) : accent,
        name: true,
      ),
      under: kind == TrainingKind.strength
          ? DialLabel(
              l10n.strengthSetOf(timer.round, timer.rounds).toUpperCase(),
              accent,
            )
          : null,
    ),
  };
}

/// Pull-ups and dips add the load to body weight, so theirs has a plus.
String _strengthLoad(
  AppLocalizations l10n,
  MeasurementSystem system,
  StandardMove? move,
  double kg,
) {
  final bool added =
      move == StandardMove.strengthChin || move == StandardMove.strengthDip;
  final String load = system == MeasurementSystem.metric
      ? programWeight(l10n.localeName, kg)
      : '${(kg * BodyWeight.poundsPerKilogram).round()}';
  final String unit = BodyWeight.unit(system).toUpperCase();
  // The mark keeps the plus and the unit in place in a right-to-left language.
  return '\u200E${added ? '+' : ''}$load $unit';
}

/// Active work is red, rest and easy pace are green, the opening countdown
/// is orange. The clock digits stay on their own color.
Color _timerPhaseColor(AppPalette palette, AdvancedTimer timer) {
  if (timer.cardioCooldown || timer.standardCooldown || timer.emomCooldown) {
    return palette.zone2;
  }
  if (timer.segment == TimerSegment.intro) {
    return palette.amber;
  }
  if (timer.mode == AdvancedTimerMode.stopwatch) {
    return palette.live;
  }
  return switch (timer.segment) {
    TimerSegment.intro => palette.amber,
    TimerSegment.rest => palette.live,
    TimerSegment.ready ||
    TimerSegment.work ||
    TimerSegment.finished => palette.rest,
  };
}

String _activeLine(
  BuildContext context,
  AdvancedTimer timer,
  EmomPlan? plan,
  List<StandardMove> standardMoves,
  StrengthPlan? strengthPlan,
  CardioModality? cardioModality,
  TrainingKind kind,
) {
  final l10n = context.l10n;
  if (kind == TrainingKind.cardio) {
    if (cardioModality != null) {
      return cardioModalityName(l10n, cardioModality).toUpperCase();
    }
    return l10n.work.toUpperCase();
  }
  if (kind == TrainingKind.emom) {
    return _exerciseLine(context, timer, plan);
  }
  if (kind == TrainingKind.strength) {
    final move = strengthPlan?.moveAt(timer.exercise);
    if (move != null) {
      return strengthDialTitle(l10n, move).toUpperCase();
    }
    return l10n.strengthTitle.toUpperCase();
  }
  final move = _standardMove(kind, timer.round, standardMoves);
  if (move == null) {
    return l10n.emomExerciseOf(timer.round, timer.rounds).toUpperCase();
  }
  return standardMoveTitle(l10n, move).toUpperCase();
}

String? _strengthDoneLabel(
  BuildContext context,
  AdvancedTimer timer,
  VoidCallback? onDoneSet,
) {
  if (onDoneSet == null) {
    return null;
  }
  if (timer.segment == TimerSegment.work && timer.strengthSetOpen) {
    return context.l10n.doneSet.toUpperCase();
  }
  return null;
}

/// The lift that starts when this between-exercise rest ends.
String? _nextStrengthLift(
  BuildContext context,
  AdvancedTimer timer,
  StrengthPlan? strengthPlan,
) {
  final next = strengthPlan?.moveAt(timer.exercise + 1);
  if (next == null) {
    return null;
  }
  return strengthDialTitle(context.l10n, next).toUpperCase();
}

/// Cardio has no exercise list. The figure slot still loops one effort.
const StandardMove _cardioFigure = StandardMove.goldBurpee;

String sessionScreenTitle(AppLocalizations l10n, TrainingKind kind) {
  return switch (kind) {
    TrainingKind.gold => l10n.standardGold,
    TrainingKind.silver => l10n.standardSilver,
    TrainingKind.bronze => l10n.standardBronze,
    TrainingKind.cardio => l10n.cardioSessionTitle,
    TrainingKind.lightCardio => l10n.lightCardioSessionTitle,
    TrainingKind.emom => 'EMOM',
    TrainingKind.speedFit => 'Speed Fit',
    TrainingKind.strength => l10n.strengthTitle,
  };
}

/// The stick figure keeps one purple on every training that draws it.
const Color _exerciseFigureColor = Color(0xFF818CF8);

Color _dialNameInk(AppPalette palette) {
  return palette.brightness == Brightness.dark
      ? const Color(0xFFFFFFFF)
      : palette.onSurface;
}

bool _sessionCooldown(AdvancedTimer timer) =>
    timer.strengthCooldown ||
    timer.cardioCooldown ||
    timer.standardCooldown ||
    timer.emomCooldown;

/// Figure beside the dial is hidden during the final cooldown minute.
StandardMove? _dialFigureMove(
  AdvancedTimer timer,
  TrainingKind kind,
  EmomPlan? plan,
  List<StandardMove> standardMoves,
  StrengthPlan? strengthPlan, {
  StandardMove? prefer,
}) {
  if (_sessionCooldown(timer)) {
    return null;
  }
  return prefer ?? _sessionMove(kind, plan, standardMoves, strengthPlan, timer);
}

StandardMove? _sessionMove(
  TrainingKind kind,
  EmomPlan? plan,
  List<StandardMove> standardMoves,
  StrengthPlan? strengthPlan,
  AdvancedTimer timer,
) {
  if (kind == TrainingKind.emom) {
    return plan?.moveAt(timer.exercise);
  }
  if (kind == TrainingKind.strength) {
    return strengthPlan?.moveAt(timer.exercise);
  }
  if (kind == TrainingKind.cardio || kind == TrainingKind.lightCardio) {
    return _cardioFigure;
  }
  return _standardMove(kind, timer.round, standardMoves);
}

/// The exercise that starts when this rest ends.
///
/// A rest keeps the round that just finished, so the next one is the following
/// round. A rest that already points at the coming round stays on that round.
/// The cooldown after the last effort has no next exercise.
StandardMove? _upcomingMove(
  TrainingKind kind,
  AdvancedTimer timer,
  EmomPlan? plan,
  List<StandardMove> standardMoves,
  StrengthPlan? strengthPlan,
) {
  if (_sessionCooldown(timer)) {
    return null;
  }
  if (kind == TrainingKind.emom) {
    return plan?.moveAt(timer.exercise + 1);
  }
  if (kind == TrainingKind.strength) {
    return timer.strengthBetweenExercises
        ? strengthPlan?.moveAt(timer.exercise + 1)
        : null;
  }
  final int nextRound = timer.restFirst ? timer.round : timer.round + 1;
  if (nextRound > timer.rounds) {
    return null;
  }
  return _standardMove(kind, nextRound, standardMoves);
}

/// The ring during a rest: the word over the clock, what comes next under it.
DialContent _restContent(
  BuildContext context,
  AdvancedTimer timer,
  StrengthPlan? strengthPlan,
  TrainingKind kind,
  StandardMove? next,
) {
  final AppLocalizations l10n = context.l10n;
  final AppPalette palette = AppPalette.of(context);
  final Color phase = _timerPhaseColor(palette, timer);
  final Color nameInk = _dialNameInk(palette);
  if (_sessionCooldown(timer)) {
    return DialContent(
      label: DialLabel(l10n.strengthCooldown.toUpperCase(), phase),
    );
  }
  if (kind == TrainingKind.cardio && timer.restFirst) {
    return DialContent(
      label: DialLabel(l10n.cardioEasyPace.toUpperCase(), phase),
    );
  }
  final DialLabel rest = DialLabel(l10n.rest.toUpperCase(), phase);
  if (kind == TrainingKind.strength && !timer.strengthBetweenExercises) {
    final List<String> parts = l10n
        .strengthSetArrow(
          timer.round,
          timer.round >= timer.rounds ? 1 : timer.round + 1,
        )
        .toUpperCase()
        .split('→');
    return DialContent(
      above: rest,
      handoff: (before: parts.first.trim(), after: parts.last.trim()),
      handoffColor: phase,
    );
  }
  final DialLabel? label = switch (kind) {
    TrainingKind.strength => switch (_nextStrengthLift(
      context,
      timer,
      strengthPlan,
    )) {
      final String name => DialLabel(name, nameInk, name: true),
      null => null,
    },
    TrainingKind.cardio =>
      timer.round < timer.rounds
          ? DialLabel(l10n.prepareRound(timer.round + 1).toUpperCase(), phase)
          : null,
    _ when next != null => DialLabel(
      standardMoveTitle(l10n, next).toUpperCase(),
      nameInk,
      name: true,
    ),
    TrainingKind.emom when timer.exercise < timer.exerciseCount => DialLabel(
      l10n
          .emomExerciseOf(timer.exercise + 1, timer.exerciseCount)
          .toUpperCase(),
      nameInk,
      name: true,
    ),
    _ => null,
  };
  return DialContent(above: rest, label: label);
}

/// The set now underway, counted across every lift. Rest keeps the set that
/// just finished, and the next set steps the corner up when that rest ends.
int _strengthSetsDone(AdvancedTimer timer) {
  final before = (timer.exercise - 1) * timer.rounds;
  return before + timer.round;
}

StandardMove? _standardMove(
  TrainingKind kind,
  int round,
  List<StandardMove> chosen,
) {
  final StandardLevel? level = switch (kind) {
    TrainingKind.gold => StandardLevel.gold,
    TrainingKind.silver => StandardLevel.silver,
    TrainingKind.bronze => StandardLevel.bronze,
    _ => null,
  };
  if (level == null) {
    return null;
  }
  final moves = chosen.isEmpty ? level.moves : chosen;
  final index = round - 1;
  if (index < 0 || index >= moves.length) {
    return null;
  }
  return moves[index];
}

String _exerciseLine(
  BuildContext context,
  AdvancedTimer timer,
  EmomPlan? plan,
) {
  final move = plan?.moveAt(timer.exercise);
  if (move != null) {
    return standardMoveTitle(context.l10n, move).toUpperCase();
  }
  return context.l10n
      .emomExerciseOf(timer.exercise, timer.exerciseCount)
      .toUpperCase();
}

class _RestPhase extends ConsumerWidget {
  const _RestPhase({
    required this.timer,
    required this.plan,
    required this.standardMoves,
    required this.strengthPlan,
    required this.kind,
    required this.target,
    required this.heart,
    required this.chartFrom,
    required this.onStartOrPause,
    required this.onReset,
    required this.onSkipRest,
    required this.warmupMove,
    required this.warmupPlannedKg,
    required this.onWarmupPlannedKg,
    required this.onCloseWarmup,
  });

  final AdvancedTimer timer;
  final EmomPlan? plan;
  final List<StandardMove> standardMoves;
  final StrengthPlan? strengthPlan;
  final TrainingKind kind;
  final Duration? target;
  final HeartRateMonitorState heart;
  final DateTime chartFrom;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;
  final VoidCallback? onSkipRest;
  final StandardMove? warmupMove;
  final double? warmupPlannedKg;
  final ValueChanged<double>? onWarmupPlannedKg;
  final VoidCallback? onCloseWarmup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(heartRateZonesProvider);
    final bool cooldown = _sessionCooldown(timer);
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final StandardMove? next = _upcomingMove(
      kind,
      timer,
      plan,
      standardMoves,
      strengthPlan,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: <Widget>[
        Center(
          child: SessionTelemetryChip(
            deviceName: heart.telemetryLinked
                ? heart.telemetryDevice?.name
                : null,
            linked: heart.telemetryLinked,
            onTap: heart.telemetryLinked
                ? null
                : () => context.push('/heart-rate/devices'),
          ),
        ),
        const SizedBox(height: 8),
        _PhaseDial(
          timer: timer,
          color: _timerPhaseColor(palette, timer),
          content: _restContent(context, timer, strengthPlan, kind, next),
          running: timer.running,
          idleLabel: context.l10n.continueLabel.toUpperCase(),
          onStartOrPause: onStartOrPause,
          onReset: onReset,
          primaryLabel: cooldown || onSkipRest == null
              ? null
              : l10n.skipRest.toUpperCase(),
          onPrimary: cooldown ? null : onSkipRest,
          aside: SessionHeartReadout(
            heart: heart,
            zones: zones,
            chartFrom: chartFrom,
            numberSize: 32 * dialScale(_ringWidth(context)),
          ),
          athlete: _dialFigureMove(
            timer,
            kind,
            plan,
            standardMoves,
            strengthPlan,
            prefer: next,
          ),
          athleteColor: _exerciseFigureColor,
          mark: _dialMark(context, timer, kind, target),
        ),
        const SizedBox(height: 16),
        _HeartChart(
          heart: heart,
          zones: zones,
          chartFrom: chartFrom,
          warmupMove: warmupMove,
          warmupPlannedKg: warmupPlannedKg,
          onWarmupPlannedKg: onWarmupPlannedKg,
          onCloseWarmup: onCloseWarmup,
        ),
        const SizedBox(height: 12),
        const _CoachCue(),
      ],
    );
  }
}

class _HeartChart extends StatelessWidget {
  const _HeartChart({
    required this.heart,
    required this.zones,
    required this.chartFrom,
    required this.warmupMove,
    required this.warmupPlannedKg,
    required this.onWarmupPlannedKg,
    required this.onCloseWarmup,
  });

  final HeartRateMonitorState heart;
  final HeartRateZoneScale zones;
  final DateTime chartFrom;
  final StandardMove? warmupMove;
  final double? warmupPlannedKg;
  final ValueChanged<double>? onWarmupPlannedKg;
  final VoidCallback? onCloseWarmup;

  @override
  Widget build(BuildContext context) {
    final StandardMove? move = warmupMove;
    final bool open =
        move != null && onCloseWarmup != null && onWarmupPlannedKg != null;
    return Column(
      children: <Widget>[
        _WarmupInsert(
          key: _warmupInsertKey,
          child: open
              ? Padding(
                  key: ValueKey<StandardMove>(move),
                  padding: const EdgeInsets.only(bottom: 16),
                  child: StrengthWarmupCard(
                    move: move,
                    initialPlannedKg: warmupPlannedKg,
                    onPlannedKg: onWarmupPlannedKg!,
                    onClose: onCloseWarmup!,
                  ),
                )
              : null,
        ),
        SessionHeartCard(heart: heart, zones: zones, chartFrom: chartFrom),
      ],
    );
  }
}

/// One slot shared by the work and rest screens, so the card can ease out
/// when a set is confirmed and the phase widget is replaced.
final GlobalKey _warmupInsertKey = GlobalKey();

/// Grows the warmup card in over half a second, with a small bubble overshoot.
class _WarmupInsert extends StatefulWidget {
  const _WarmupInsert({required this.child, super.key});

  final Widget? child;

  @override
  State<_WarmupInsert> createState() => _WarmupInsertState();
}

class _WarmupInsertState extends State<_WarmupInsert>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 500);

  late final AnimationController _controller;
  late final CurvedAnimation _size;
  late final CurvedAnimation _scale;
  late final CurvedAnimation _fade;
  Widget? _shown;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration);
    _size = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _scale = CurvedAnimation(
      parent: _controller,
      curve: const _BubbleCurve(),
      reverseCurve: Curves.easeIn,
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.28, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );
    _controller.addStatusListener(_onStatus);
    _shown = widget.child;
    if (widget.child != null) {
      _controller.value = 1;
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed &&
        widget.child == null &&
        mounted) {
      setState(() => _shown = null);
    }
  }

  @override
  void didUpdateWidget(covariant _WarmupInsert oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child != null) {
      _shown = widget.child;
      if (oldWidget.child == null ||
          widget.child!.key != oldWidget.child?.key) {
        _controller.forward(from: 0);
      }
    } else if (oldWidget.child != null) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _size.dispose();
    _scale.dispose();
    _fade.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget? shown = _shown;
    if (shown == null) {
      return const SizedBox(width: double.infinity);
    }
    return SizeTransition(
      sizeFactor: _size,
      axisAlignment: -1,
      child: FadeTransition(
        opacity: _fade,
        child: ScaleTransition(
          scale: _scale,
          alignment: Alignment.topCenter,
          child: shown,
        ),
      ),
    );
  }
}

/// Inflates past full size, settles back, then rests. One soft bubble pulse.
class _BubbleCurve extends Curve {
  const _BubbleCurve();

  @override
  double transformInternal(double t) {
    if (t < 0.62) {
      return lerpDouble(0.86, 1.06, Curves.easeOut.transform(t / 0.62))!;
    }
    if (t < 0.82) {
      return lerpDouble(
        1.06,
        0.97,
        Curves.easeInOut.transform((t - 0.62) / 0.2),
      )!;
    }
    return lerpDouble(0.97, 1, Curves.easeOut.transform((t - 0.82) / 0.18))!;
  }
}

/// A caption and its number in a corner beside the ring.
typedef _DialMark = ({String label, String value});

/// Top right of the ring: how far the training has come.
///
/// EMOM counts the minutes of one exercise and names its place in the caption.
/// The minutes of the whole training are too long for the corner.
_DialMark? _dialMark(
  BuildContext context,
  AdvancedTimer timer,
  TrainingKind kind,
  Duration? target,
) {
  final AppLocalizations l10n = context.l10n;
  return switch (kind) {
    TrainingKind.lightCardio =>
      target == null || target <= Duration.zero
          ? null
          : (label: l10n.durationLabel, value: _minuteClock(target)),
    TrainingKind.emom => (
      label: l10n.emomExerciseOf(timer.exercise, timer.exerciseCount),
      value: l10n.emomRoundOf(timer.round, timer.emomsFor(timer.exercise)),
    ),
    TrainingKind.strength => (
      label: l10n.strengthDoneSets,
      value: l10n.emomRoundOf(
        _strengthSetsDone(timer),
        timer.exerciseCount * timer.rounds,
      ),
    ),
    _ => (
      label: l10n.roundLabel,
      value: l10n.emomRoundOf(
        math.min(timer.round, timer.rounds),
        timer.rounds,
      ),
    ),
  };
}

/// The ring takes the same share of every display.
double _ringWidth(BuildContext context) =>
    MediaQuery.sizeOf(context).width * 3 / 5;

class _PhaseDial extends StatefulWidget {
  const _PhaseDial({
    required this.timer,
    required this.color,
    required this.content,
    required this.running,
    this.idlePrompt = false,
    required this.idleLabel,
    required this.onStartOrPause,
    required this.onReset,
    this.primaryLabel,
    this.onPrimary,
    this.hidePrimary = false,
    this.aside,
    this.athlete,
    this.athleteColor,
    this.mark,
    this.lowerMark,
    this.showClock = true,
  });

  final AdvancedTimer timer;
  final Color color;
  final DialContent content;
  final bool running;

  /// The interval has not started. The dial offers a tap instead of the
  /// first window, which has not begun.
  final bool idlePrompt;
  final String idleLabel;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;

  /// Replaces the start and pause button. Strength uses Done set.
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final bool hidePrimary;
  final Widget? aside;
  final StandardMove? athlete;
  final Color? athleteColor;
  final _DialMark? mark;

  /// Bottom right, outside the ring.
  final _DialMark? lowerMark;
  final bool showClock;

  @override
  State<_PhaseDial> createState() => _PhaseDialState();
}

class _PhaseDialState extends State<_PhaseDial>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frames = _FramePulse();
  late int _second;

  @override
  void initState() {
    super.initState();
    _second = widget.timer.shown(DateTime.now()).inSeconds;
    _ticker = createTicker((Duration _) {
      _frames.ping();
      final second = widget.timer.shown(DateTime.now()).inSeconds;
      if (second != _second && mounted) {
        setState(() => _second = second);
      }
    });
    _follow();
  }

  @override
  void didUpdateWidget(_PhaseDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    _second = widget.timer.shown(DateTime.now()).inSeconds;
    _follow();
  }

  void _follow() {
    if (widget.timer.followsWallClock) {
      if (!_ticker.isActive) {
        _ticker.start();
      }
      return;
    }
    if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frames.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timer = widget.timer;
    final palette = AppPalette.of(context);
    final night = palette.brightness == Brightness.dark;
    final timeColor = night ? const Color(0xFFFFFFFF) : palette.onSurface;
    final awaitingStart = widget.idlePrompt;
    final primaryInk = widget.color == palette.rest
        ? palette.onRest
        : (night ? const Color(0xFF020617) : palette.onAmber);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final size = math.min(_ringWidth(context), constraints.maxWidth);
        final side = (constraints.maxWidth - size) / 2;
        final StandardMove? athlete = widget.athlete;
        final bool clip = athlete != null && exercisePlaysClip(athlete);
        final double figureHeight = clip ? size / 2 : (side - 4) * 132 / 120;
        final double figureWidth = clip
            ? math.max(side - 4, figureHeight * ChromaKeyVideo.frameAspect)
            : side - 4;
        final ring = SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              RepaintBoundary(
                child: CustomPaint(
                  painter: _RingPainter(
                    timer: timer,
                    color: widget.color,
                    track: night ? const Color(0xFF172033) : palette.shell,
                    frames: _frames,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              if (awaitingStart)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onStartOrPause,
                  child: SessionDialFace(
                    ring: size,
                    clockColor: timeColor,
                    content: DialContent(
                      label: DialLabel(
                        context.l10n.tapToStart.toUpperCase(),
                        timeColor,
                      ),
                    ),
                  ),
                )
              else
                SessionDialFace(
                  ring: size,
                  clock: widget.showClock
                      ? _minuteClock(timer.shown(DateTime.now()))
                      : null,
                  clockColor: timeColor,
                  content: widget.content,
                ),
            ],
          ),
        );
        return Column(
          children: <Widget>[
            // The ring keeps its size when the phone enlarges text, so the
            // texts in and around it keep theirs.
            MediaQuery.withNoTextScaling(
              child: SizedBox(
                width: constraints.maxWidth,
                height: size,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    ring,
                    if (widget.aside != null && side > 0)
                      Positioned(
                        left: 0,
                        top: 4,
                        width: side,
                        child: Align(
                          alignment: Alignment.topRight,
                          child: widget.aside,
                        ),
                      ),
                    if (widget.mark case final _DialMark mark when side > 0)
                      Positioned(
                        right: 0,
                        top: SessionCornerMark.inset,
                        child: SessionCornerMark(
                          label: mark.label,
                          value: mark.value,
                          ring: size,
                          side: side,
                        ),
                      ),
                    if (widget.lowerMark case final _DialMark mark
                        when side > 0)
                      Positioned(
                        right: 0,
                        bottom: SessionCornerMark.inset,
                        child: SessionCornerMark(
                          label: mark.label,
                          value: mark.value,
                          ring: size,
                          side: side,
                          bottom: true,
                        ),
                      ),
                    if (widget.athlete != null && (clip || side > 8))
                      Positioned(
                        left: 0,
                        bottom: 4,
                        width: clip ? math.max(side, figureWidth) : side,
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: ExerciseFigure(
                            key: ValueKey<StandardMove>(widget.athlete!),
                            color: widget.athleteColor ?? widget.color,
                            moves: <StandardMove>[widget.athlete!],
                            width: figureWidth,
                            height: figureHeight,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                if (!widget.hidePrimary)
                  Expanded(
                    child: _TimerButton(
                      label:
                          widget.primaryLabel ??
                          (widget.running
                              ? context.l10n.pause.toUpperCase()
                              : widget.idleLabel),
                      icon: widget.primaryLabel != null
                          ? Icons.check
                          : widget.running
                          ? Icons.pause
                          : Icons.play_arrow,
                      background: widget.color,
                      foreground: primaryInk,
                      glow: widget.color,
                      onPressed: widget.primaryLabel != null
                          ? widget.onPrimary!
                          : widget.onStartOrPause,
                    ),
                  ),
                if (!widget.hidePrimary) const SizedBox(width: 12),
                Expanded(
                  child: _TimerButton(
                    label: context.l10n.stop.toUpperCase(),
                    icon: Icons.stop_rounded,
                    background: const Color(0xE60F172A),
                    foreground: const Color(0xFFFB7185),
                    border: const Color(0x66E11D48),
                    onPressed: widget.onReset,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Asks the ring to repaint. Listeners paint; they do not rebuild the dial.
class _FramePulse extends ChangeNotifier {
  void ping() => notifyListeners();
}

class _TimerButton extends StatelessWidget {
  const _TimerButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.border,
    this.glow,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;
  final Color? border;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: glow == null
            ? null
            : <BoxShadow>[
                BoxShadow(color: glow!.withValues(alpha: 0.25), blurRadius: 16),
              ],
      ),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            side: BorderSide(color: border ?? const Color(0x00000000)),
          ),
          textStyle: _timerButtonStyle,
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.timer,
    required this.color,
    required this.track,
    required _FramePulse frames,
  }) : super(repaint: frames);

  final AdvancedTimer timer;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final radius = (size.shortestSide - stroke) / 2 - 2;
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    final sweep =
        timer.segmentProgress(DateTime.now()).clamp(0, 1) * math.pi * 2;
    if (sweep <= 0) {
      return;
    }
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + 6
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.28),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.timer != timer ||
        oldDelegate.color != color ||
        oldDelegate.track != track;
  }
}

/// Strap that is feeding the session, or the prompt to connect one.
class SessionTelemetryChip extends StatelessWidget {
  const SessionTelemetryChip({
    required this.deviceName,
    required this.linked,
    this.onTap,
    super.key,
  });

  final String? deviceName;
  final bool linked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final connected =
        linked && deviceName != null && deviceName!.trim().isNotEmpty;
    final l10n = context.l10n;
    final label = connected
        ? l10n.liveTelemetry(deviceName!.trim()).toUpperCase()
        : l10n.connectChestStrap.toUpperCase();
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).shell,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: connected
                      ? AppPalette.of(context).live
                      : AppPalette.of(context).outline,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _captionStyle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Live pulse chart used on EMOM and Speed Fit: zone strip, then the trace.
class SessionHeartCard extends StatefulWidget {
  const SessionHeartCard({
    required this.heart,
    required this.zones,
    required this.chartFrom,
    super.key,
  });

  final HeartRateMonitorState heart;
  final HeartRateZoneScale zones;
  final DateTime chartFrom;

  @override
  State<SessionHeartCard> createState() => _SessionHeartCardState();
}

class _SessionHeartCardState extends State<SessionHeartCard>
    with SingleTickerProviderStateMixin {
  static const double _frame = SessionChartFrame.inset;
  static const double _chartHeight = SessionChartFrame.chartHeight;
  static const Duration _zoomDuration = Duration(milliseconds: 320);

  late final AnimationController _zoom;
  var _expanded = false;

  @override
  void initState() {
    super.initState();
    _zoom = AnimationController(vsync: this, duration: _zoomDuration);
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _toggle() {
    _expanded = !_expanded;
    if (MediaQuery.disableAnimationsOf(context)) {
      _zoom.value = _expanded ? 1 : 0;
      return;
    }
    if (_expanded) {
      unawaited(_zoom.forward());
    } else {
      unawaited(_zoom.reverse());
    }
  }

  @override
  Widget build(BuildContext context) {
    final heart = widget.heart;
    final zones = widget.zones;
    final chartFrom = widget.chartFrom;
    final linked = heart.telemetryLinked;
    final session = heart.telemetrySession;
    final samples = _samplesSince(session?.chartSamples, chartFrom);
    final latest = linked ? session?.latest : null;
    final bpm = latest != null && !latest.timestamp.isBefore(chartFrom)
        ? latest.bpm
        : null;
    final zone = bpm == null ? null : zones.zoneFor(bpm);
    final palette = AppPalette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _zoom,
        builder: (BuildContext context, Widget? child) {
          final t = Curves.easeInOutCubic.transform(_zoom.value);
          final pad = lerpDouble(_frame, 0, t)!;
          final chartHeight = lerpDouble(
            _chartHeight,
            _chartHeight + _frame * 2,
            t,
          )!;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: Color.lerp(palette.surfaceLow, palette.canvas, t),
              borderRadius: BorderRadius.circular(lerpDouble(12, 0, t)!),
            ),
            child: Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  child!,
                  const SizedBox(height: SessionChartFrame.stripGap),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(lerpDouble(8, 12, t)!),
                    child: linked
                        ? ColoredBox(
                            color: palette.canvas,
                            child: HeartRateChart(
                              samples: samples,
                              zones: zones,
                              startedAt: chartFrom,
                              chartHeight: chartHeight,
                            ),
                          )
                        : _ChartStrapPrompt(
                            zones: zones,
                            chartHeight: chartHeight,
                            samples: samples,
                            chartFrom: chartFrom,
                          ),
                  ),
                ],
              ),
            ),
          );
        },
        child: SizedBox(
          height: SessionChartFrame.stripHeight,
          child: _ZoneStrip(active: zone?.number),
        ),
      ),
    );
  }
}

class _ChartStrapPrompt extends StatelessWidget {
  const _ChartStrapPrompt({
    required this.zones,
    required this.chartHeight,
    required this.samples,
    required this.chartFrom,
  });

  final HeartRateZoneScale zones;
  final double chartHeight;
  final List<HeartRateMeasurement> samples;
  final DateTime chartFrom;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        IgnorePointer(
          child: ColoredBox(
            color: AppPalette.of(context).canvas,
            child: HeartRateChart(
              samples: samples,
              zones: zones,
              startedAt: chartFrom,
              style: HeartRateChartStyle.mask,
              chartHeight: chartHeight,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                context.l10n.connectStrapHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppPalette.of(context).onSurface),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.push('/heart-rate/devices'),
                child: Text(context.l10n.findStrap),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Heart icon and the latest BPM, beside the session control.
///
/// With no live strap the number is blank. A dropped link is not a pulse.
class SessionHeartReadout extends StatelessWidget {
  const SessionHeartReadout({
    required this.heart,
    required this.zones,
    required this.chartFrom,
    this.numberSize = 32,
    super.key,
  });

  final HeartRateMonitorState heart;
  final HeartRateZoneScale zones;
  final DateTime chartFrom;
  final double numberSize;

  @override
  Widget build(BuildContext context) {
    final latest = heart.telemetryLinked
        ? heart.telemetrySession?.latest
        : null;
    final bpm = latest != null && !latest.timestamp.isBefore(chartFrom)
        ? latest.bpm
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: rightEdge(Directionality.of(context)),
      children: <Widget>[
        Icon(Icons.favorite, color: AppPalette.of(context).rest, size: 22),
        const SizedBox(height: 6),
        Text(
          bpm == null ? '--' : '$bpm',
          style: sessionNumberStyle(numberSize),
        ),
        Text(context.l10n.bpm, style: _stripStyle),
      ],
    );
  }
}

class _ZoneStrip extends StatelessWidget {
  const _ZoneStrip({required this.active});

  final int? active;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (var number = 1; number <= 5; number++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: number == 1 ? 0 : 4),
              child: _ZoneMark(number: number, active: number == active),
            ),
          ),
      ],
    );
  }
}

class _ZoneMark extends StatelessWidget {
  const _ZoneMark({required this.number, required this.active});

  final int number;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = AppPalette.of(context).zone(number);
    return Column(
      children: <Widget>[
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: active ? color : color.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(2),
            boxShadow: active
                ? <BoxShadow>[BoxShadow(color: color, blurRadius: 8)]
                : null,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          number == 3 && active
              ? context.l10n.zoneAerobic.toUpperCase()
              : 'Z$number',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _captionStyle.copyWith(
            color: active ? color : AppPalette.of(context).onSurfaceVariant,
            fontSize: 9,
          ),
        ),
      ],
    );
  }
}

class _CoachCue extends StatelessWidget {
  const _CoachCue();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surfaceLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppPalette.of(context).rest.withValues(alpha: 0.2),
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Icon(
                  Icons.air,
                  color: AppPalette.of(context).rest,
                  size: 20,
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.l10n.coachCue.toUpperCase(),
                    style: _captionStyle,
                  ),
                  SizedBox(height: 2),
                  Text(
                    context.l10n.coachBreath,
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 13,
                      height: 18 / 13,
                      fontWeight: FontWeight.w600,
                      fontVariations: <FontVariation>[
                        FontVariation('wght', 600),
                      ],
                      color: AppPalette.of(context).onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<HeartRateMeasurement> _samplesSince(
  List<HeartRateMeasurement>? samples,
  DateTime from,
) {
  if (samples == null || samples.isEmpty) {
    return const <HeartRateMeasurement>[];
  }
  return <HeartRateMeasurement>[
    for (final sample in samples)
      if (!sample.timestamp.isBefore(from)) sample,
  ];
}

String _minuteClock(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  final shortMinutes = duration.inMinutes.remainder(60);
  return '$shortMinutes:$seconds';
}

const TextStyle _timerButtonStyle = TextStyle(
  fontFamily: AppFonts.display,
  fontSize: 14,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.8,
  fontVariations: <FontVariation>[FontVariation('wght', 700)],
);

const TextStyle _captionStyle = TextStyle(
  fontFamily: AppFonts.body,
  fontSize: 10,
  height: 14 / 10,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.8,
  fontVariations: <FontVariation>[FontVariation('wght', 700)],
);

const TextStyle _stripStyle = TextStyle(
  fontFamily: AppFonts.body,
  fontSize: 12,
  height: 16 / 12,
  fontWeight: FontWeight.w600,
  letterSpacing: 0.72,
  fontVariations: <FontVariation>[FontVariation('wght', 600)],
);
