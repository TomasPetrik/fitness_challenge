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
          lines: _workLines(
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
              : SessionCornerMark(
                  label: context.l10n.repetitions,
                  value: '$repetitions',
                ),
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

List<_DialLine> _workLines(
  BuildContext context,
  AdvancedTimer timer,
  EmomPlan? plan,
  List<StandardMove> standardMoves,
  StrengthPlan? strengthPlan,
  CardioModality? cardioModality,
  TrainingKind kind, {
  String? strengthLoad,
}) {
  final l10n = context.l10n;
  final palette = AppPalette.of(context);
  final accent = _timerPhaseColor(palette, timer);
  final nameInk = _dialNameInk(palette);
  final large = kind == TrainingKind.strength || kind == TrainingKind.cardio;
  final standard =
      kind == TrainingKind.gold ||
      kind == TrainingKind.silver ||
      kind == TrainingKind.bronze;
  return switch (timer.segment) {
    TimerSegment.intro => <_DialLine>[
      _DialLine(l10n.preparation.toUpperCase(), accent, large: true),
    ],
    TimerSegment.finished => <_DialLine>[
      _DialLine(l10n.phaseFinished.toUpperCase(), accent, large: large),
    ],
    _ when kind == TrainingKind.cardio && timer.sprintCues => <_DialLine>[
      _DialLine(l10n.cardioSprint.toUpperCase(), accent, large: true),
    ],
    _ when kind == TrainingKind.cardio && timer.tempoCues => <_DialLine>[
      _DialLine(l10n.cardioSteady.toUpperCase(), accent, large: true),
    ],
    _ when kind == TrainingKind.lightCardio => <_DialLine>[
      _DialLine(l10n.cardioEasyPace.toUpperCase(), accent, large: true),
    ],
    _ => <_DialLine>[
      if (kind == TrainingKind.strength)
        _DialLine(
          '',
          accent,
          large: true,
          above: true,
          child: Text(
            strengthLoad ?? l10n.strengthSetNow.toUpperCase(),
            maxLines: 1,
            softWrap: false,
            style: _nextLiftStyle(accent),
          ),
        ),
      _DialLine(
        _activeLine(
          context,
          timer,
          plan,
          standardMoves,
          strengthPlan,
          cardioModality,
          kind,
        ),
        kind == TrainingKind.strength ? nameInk : accent,
        large: true,
        wide: kind == TrainingKind.strength,
        fontSize: _exerciseName(kind) ? _exerciseNameSize : null,
      ),
      if (!standard && kind == TrainingKind.strength)
        _DialLine(
          '',
          accent,
          large: true,
          child: Text(
            _roundLine(context, timer, kind),
            maxLines: 1,
            softWrap: false,
            style: _nextLiftStyle(accent),
          ),
        )
      else if (!standard)
        _DialLine(_roundLine(context, timer, kind), accent, large: true),
    ],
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

String _roundLine(
  BuildContext context,
  AdvancedTimer timer,
  TrainingKind kind,
) {
  final l10n = context.l10n;
  if (kind == TrainingKind.emom) {
    return l10n
        .emomRoundOf(timer.round, timer.emomsFor(timer.exercise))
        .toUpperCase();
  }
  if (kind == TrainingKind.strength) {
    return l10n.strengthSetOf(timer.round, timer.rounds).toUpperCase();
  }
  return l10n.roundOf(timer.round, timer.rounds).toUpperCase();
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

/// Exercise names inside the dial. Other labels keep the smaller caption size.
const double _exerciseNameSize = 44;

bool _exerciseName(TrainingKind kind) {
  return kind == TrainingKind.strength ||
      kind == TrainingKind.emom ||
      kind == TrainingKind.gold ||
      kind == TrainingKind.silver ||
      kind == TrainingKind.bronze;
}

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

/// The exercise that starts when this Gold, Silver, or Bronze rest ends.
///
/// A rest keeps the round that just finished, so the next one is the following
/// round. A rest that already points at the coming round stays on that round.
/// The cooldown after the last effort has no next exercise.
StandardMove? _upcomingStandardMove(
  TrainingKind kind,
  AdvancedTimer timer,
  List<StandardMove> standardMoves,
) {
  if (timer.standardCooldown ||
      (kind != TrainingKind.gold &&
          kind != TrainingKind.silver &&
          kind != TrainingKind.bronze)) {
    return null;
  }
  final int nextRound = timer.restFirst ? timer.round : timer.round + 1;
  if (nextRound > timer.rounds) {
    return null;
  }
  return _standardMove(kind, nextRound, standardMoves);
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
    final betweenExercises =
        kind == TrainingKind.strength && timer.strengthBetweenExercises;
    final cooldown =
        (kind == TrainingKind.strength && timer.strengthCooldown) ||
        (kind == TrainingKind.emom && timer.emomCooldown);
    final step = switch (kind) {
      TrainingKind.emom => timer.exercise,
      TrainingKind.strength when betweenExercises => timer.exercise,
      _ => timer.round,
    };
    final steps = switch (kind) {
      TrainingKind.emom => timer.exerciseCount,
      TrainingKind.strength when betweenExercises => timer.exerciseCount,
      _ => timer.rounds,
    };
    final nextStep = step + 1;
    final l10n = context.l10n;
    final cardioEasy = kind == TrainingKind.cardio && timer.restFirst;
    final pause = cardioEasy
        ? l10n.prepareRound(step)
        : switch (kind) {
            TrainingKind.cardio => l10n.pauseAfterRound(step),
            TrainingKind.strength when !betweenExercises => l10n.pauseAfterSet(
              step,
            ),
            _ => l10n.pauseAfterExercise(step),
          };
    final prepare = cardioEasy || nextStep > steps
        ? null
        : switch (kind) {
            TrainingKind.cardio => l10n.prepareRound(nextStep),
            TrainingKind.strength when !betweenExercises => l10n.prepareSet(
              nextStep,
            ),
            _ => l10n.prepareExercise(nextStep),
          };
    final palette = AppPalette.of(context);
    final phaseInk = _timerPhaseColor(palette, timer);
    final nameInk = _dialNameInk(palette);
    final nextLift = betweenExercises
        ? _nextStrengthLift(context, timer, strengthPlan)
        : null;
    final setArrow = !cooldown && nextLift == null;
    final nextMove = betweenExercises
        ? strengthPlan?.moveAt(timer.exercise + 1)
        : null;
    final StandardMove? nextStandard = _upcomingStandardMove(
      kind,
      timer,
      standardMoves,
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
          color: phaseInk,
          lines: timer.cardioCooldown
              ? <_DialLine>[
                  _DialLine(
                    l10n.strengthCooldown.toUpperCase(),
                    phaseInk,
                    large: true,
                  ),
                ]
              : kind == TrainingKind.strength
              ? <_DialLine>[
                  if (!cooldown)
                    _DialLine(
                      l10n.rest.toUpperCase(),
                      phaseInk,
                      large: true,
                      above: true,
                    ),
                  _DialLine(
                    cooldown
                        ? l10n.strengthCooldown.toUpperCase()
                        : (nextLift ?? ''),
                    nextLift != null ? nameInk : phaseInk,
                    large: true,
                    wide: nextLift != null,
                    fontSize: nextLift != null ? _exerciseNameSize : null,
                    child: setArrow
                        ? _SetHandoff(
                            from: timer.round,
                            to: timer.round >= timer.rounds
                                ? 1
                                : timer.round + 1,
                            color: phaseInk,
                          )
                        : null,
                  ),
                ]
              : cardioEasy
              ? <_DialLine>[
                  _DialLine(
                    l10n.cardioEasyPace.toUpperCase(),
                    phaseInk,
                    large: true,
                  ),
                ]
              : kind == TrainingKind.emom && timer.emomCooldown
              ? <_DialLine>[
                  _DialLine(
                    l10n.strengthCooldown.toUpperCase(),
                    phaseInk,
                    large: true,
                  ),
                ]
              : kind == TrainingKind.gold ||
                    kind == TrainingKind.silver ||
                    kind == TrainingKind.bronze
              ? <_DialLine>[
                  if (timer.standardCooldown)
                    _DialLine(
                      l10n.strengthCooldown.toUpperCase(),
                      phaseInk,
                      large: true,
                    )
                  else ...<_DialLine>[
                    if (nextStandard != null)
                      _DialLine(
                        standardMoveTitle(l10n, nextStandard).toUpperCase(),
                        nameInk,
                        large: true,
                        fontSize: _exerciseNameSize,
                      ),
                    _DialLine(
                      l10n.rest.toUpperCase(),
                      phaseInk,
                      large: true,
                      above: true,
                    ),
                  ],
                ]
              : <_DialLine>[
                  _DialLine(
                    l10n.restPhase.toUpperCase(),
                    phaseInk,
                    large: true,
                  ),
                  _DialLine(pause.toUpperCase(), phaseInk, large: true),
                  if (prepare != null)
                    _DialLine(prepare.toUpperCase(), phaseInk, large: true),
                ],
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
          ),
          athlete: _dialFigureMove(
            timer,
            kind,
            plan,
            standardMoves,
            strengthPlan,
            prefer: nextMove ?? nextStandard,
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

Widget? _dialMark(
  BuildContext context,
  AdvancedTimer timer,
  TrainingKind kind,
  Duration? target,
) {
  if (kind == TrainingKind.lightCardio) {
    if (target == null || target <= Duration.zero) {
      return null;
    }
    return SessionCornerMark(
      label: context.l10n.durationLabel,
      value: _minuteClock(target),
    );
  }
  return _SessionMark(timer: timer, kind: kind);
}

/// Caption over a number, in a corner beside the ring.
class SessionCornerMark extends StatelessWidget {
  const SessionCornerMark({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  /// Arabic counts "4 من 15". The word takes more room than a slash.
  static final RegExp _word = RegExp(r'\s*\p{L}+\s*', unicode: true);

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final numberColor = palette.brightness == Brightness.dark
        ? const Color(0xFFFFFFFF)
        : palette.onSurface;
    final TextStyle style = _bpmStyle.copyWith(color: numberColor);
    final Match? word = _word.firstMatch(value);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _captionStyle,
        ),
        if (word == null)
          Text(value, maxLines: 1, style: style)
        else
          Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(text: value.substring(0, word.start)),
                // Small, so the numbers stay clear of the clock in the ring.
                TextSpan(
                  text: word[0],
                  style: TextStyle(fontSize: style.fontSize! / 2),
                ),
                TextSpan(text: value.substring(word.end)),
              ],
            ),
            maxLines: 1,
            style: style,
          ),
      ],
    );
  }
}

class _SessionMark extends StatelessWidget {
  const _SessionMark({required this.timer, required this.kind});

  final AdvancedTimer timer;
  final TrainingKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = switch (kind) {
      TrainingKind.emom => timer.emomOverallMinute,
      TrainingKind.strength => _strengthSetsDone(timer),
      _ => timer.round > timer.rounds ? timer.rounds : timer.round,
    };
    final total = switch (kind) {
      TrainingKind.emom => timer.emomMinuteTotal,
      TrainingKind.strength => timer.exerciseCount * timer.rounds,
      _ => timer.rounds,
    };
    final label = kind == TrainingKind.strength
        ? l10n.strengthDoneSets
        : l10n.roundLabel;
    return SessionCornerMark(
      label: label,
      value: l10n.emomRoundOf(done, total),
    );
  }
}

class _DialLine {
  const _DialLine(
    this.text,
    this.color, {
    this.large = false,
    this.child,
    this.above = false,
    this.fontSize,
    this.wide = false,
  });

  final String text;
  final Color color;

  /// Same size as the next-lift caption under the clock.
  final bool large;

  /// Replaces [text]. Used for the drawn arrow between strength sets.
  final Widget? child;

  /// Sits above the clock. Preparation, cooldown, and the exercise stay below.
  final bool above;

  /// Overrides the large caption size. Strength names use this.
  final double? fontSize;

  /// Uses the full width inside the ring, so a short name can grow.
  final bool wide;
}

/// Puts the exercise name on the ring center, with the load above it and the
/// set below it at the same distance.
class _NameCenteredDelegate extends MultiChildLayoutDelegate {
  _NameCenteredDelegate();

  static const String topId = 'top';
  static const String nameId = 'name';
  static const String captionId = 'caption';

  @override
  Size getSize(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout(Size size) {
    const gap = 8.0;
    final loose = math.max(size.width - 16, 24.0);
    final name = layoutChild(nameId, BoxConstraints(maxWidth: loose));
    final caption = layoutChild(captionId, BoxConstraints(maxWidth: loose));
    if (hasChild(topId)) {
      final Size top = layoutChild(topId, BoxConstraints(maxWidth: loose));
      positionChild(
        topId,
        Offset(
          (size.width - top.width) / 2,
          (size.height - name.height) / 2 - gap - top.height,
        ),
      );
    }
    positionChild(
      nameId,
      Offset((size.width - name.width) / 2, (size.height - name.height) / 2),
    );
    positionChild(
      captionId,
      Offset(
        (size.width - caption.width) / 2,
        (size.height + name.height) / 2 + gap,
      ),
    );
  }

  @override
  bool shouldRelayout(covariant _NameCenteredDelegate oldDelegate) => false;
}

class _RingSlot {
  const _RingSlot(this.child, this.gap);

  final Widget child;
  final double gap;
}

List<_RingSlot> _dialSlots({
  required List<_DialLine> lines,
  required double ring,
  required bool showClock,
  required Widget? clock,
}) {
  final List<_RingSlot> slots = <_RingSlot>[];
  final List<double> heights = <double>[];
  var carried = 0.0;
  void keep(Widget child, double gap, double height) {
    slots.add(_RingSlot(child, gap));
    heights.add(height);
  }

  for (var index = 0; index < lines.length; index++) {
    if (!lines[index].above) {
      continue;
    }
    keep(
      _dialLineFace(lines[index], ring, title: !showClock && index == 0),
      carried,
      _dialLineHeight(lines[index]),
    );
    carried = lines[index].large ? 8 : 2;
  }
  if (clock != null) {
    keep(clock, carried, 88);
    carried = 0;
  }
  for (var index = 0; index < lines.length; index++) {
    if (lines[index].above) {
      continue;
    }
    final double own = showClock || index > 0
        ? (lines[index].large ? 8 : 2)
        : 0;
    keep(
      const SizedBox.shrink(),
      math.max(own, carried),
      _dialLineHeight(lines[index]),
    );
    carried = 0;
  }
  var total = 0.0;
  for (var index = 0; index < slots.length; index++) {
    total += slots[index].gap + heights[index];
  }
  var top = (ring - total) / 2;
  final List<double> orbits = <double>[];
  for (var index = 0; index < slots.length; index++) {
    top += slots[index].gap;
    orbits.add(top + heights[index] / 2 - ring / 2);
    top += heights[index];
  }
  final List<_RingSlot> placed = <_RingSlot>[];
  var slot = 0;
  carried = 0;
  for (var index = 0; index < lines.length; index++) {
    if (!lines[index].above) {
      continue;
    }
    placed.add(
      _RingSlot(
        _dialLineFace(
          lines[index],
          ring,
          title: !showClock && index == 0,
          circleCenter: orbits[slot],
        ),
        slots[slot].gap,
      ),
    );
    slot += 1;
  }
  if (clock != null) {
    placed.add(_RingSlot(clock, slots[slot].gap));
    slot += 1;
  }
  for (var index = 0; index < lines.length; index++) {
    if (lines[index].above) {
      continue;
    }
    placed.add(
      _RingSlot(
        _dialLineFace(
          lines[index],
          ring,
          title: !showClock && index == 0,
          lowerHalf: showClock,
          circleCenter: orbits[slot],
        ),
        slots[slot].gap,
      ),
    );
    slot += 1;
  }
  return placed;
}

double _dialLineHeight(_DialLine line) {
  if (line.child != null) {
    return 34;
  }
  final double font = line.fontSize ?? 30;
  final double lineHeight = font + 4;
  final int lines = line.text.contains('\n') ? 2 : 1;
  return lineHeight * lines;
}

class _RingColumn extends StatelessWidget {
  const _RingColumn({required this.slots});

  final List<_RingSlot> slots;

  @override
  Widget build(BuildContext context) {
    return CustomMultiChildLayout(
      delegate: _RingColumnDelegate(<double>[
        for (final _RingSlot slot in slots) slot.gap,
      ]),
      children: <Widget>[
        for (var index = 0; index < slots.length; index++)
          LayoutId(id: index, child: slots[index].child),
      ],
    );
  }
}

class _RingColumnDelegate extends MultiChildLayoutDelegate {
  _RingColumnDelegate(this.gaps);

  final List<double> gaps;

  @override
  Size getSize(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout(Size size) {
    final double loose = math.max(size.width - 16, 24);
    final List<Size> sizes = <Size>[];
    for (var index = 0; index < gaps.length; index++) {
      sizes.add(layoutChild(index, BoxConstraints(maxWidth: loose)));
    }
    var total = 0.0;
    for (var index = 0; index < sizes.length; index++) {
      total += gaps[index] + sizes[index].height;
    }
    var top = (size.height - total) / 2;
    for (var index = 0; index < gaps.length; index++) {
      top += gaps[index];
      positionChild(index, Offset((size.width - sizes[index].width) / 2, top));
      top += sizes[index].height;
    }
  }

  @override
  bool shouldRelayout(covariant _RingColumnDelegate oldDelegate) {
    if (oldDelegate.gaps.length != gaps.length) {
      return true;
    }
    for (var index = 0; index < gaps.length; index++) {
      if (oldDelegate.gaps[index] != gaps[index]) {
        return true;
      }
    }
    return false;
  }
}

Widget _dialLineFace(
  _DialLine line,
  double ring, {
  required bool title,
  bool lowerHalf = false,
  double? circleCenter,
}) {
  if (line.child != null) {
    return _InsideRingChild(ring: ring, child: line.child!);
  }
  if (line.above) {
    return Text(
      line.text,
      maxLines: 1,
      softWrap: false,
      textAlign: TextAlign.center,
      style: _nextLiftStyle(line.color),
    );
  }
  if (line.large) {
    return _InsideRingText(
      text: line.text,
      style: _nextLiftStyle(line.color, size: line.fontSize ?? 30),
      ring: ring,
      wide: line.wide || lowerHalf,
      lowerHalf: lowerHalf,
      circleCenter: circleCenter,
    );
  }
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      line.text,
      maxLines: 1,
      style: title ? _dialTitleStyle(line.color) : _dialLineStyle(line.color),
    ),
  );
}

class _PhaseDial extends StatefulWidget {
  const _PhaseDial({
    required this.timer,
    required this.color,
    required this.lines,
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
  final List<_DialLine> lines;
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
  final Widget? mark;

  /// Bottom right, outside the ring.
  final Widget? lowerMark;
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
        final size = math.min(
          MediaQuery.sizeOf(context).width * 3 / 5,
          constraints.maxWidth,
        );
        final side = (constraints.maxWidth - size) / 2;
        final StandardMove? athlete = widget.athlete;
        final bool clip = athlete != null && exercisePlaysClip(athlete);
        final double figureHeight = clip ? size / 2 : (side - 4) * 132 / 120;
        final double figureWidth = clip
            ? math.max(side - 4, figureHeight * ChromaKeyVideo.frameAspect)
            : side - 4;
        final List<_DialLine> top = <_DialLine>[
          for (final _DialLine line in widget.lines)
            if (line.above) line,
        ];
        final List<_DialLine> centered = <_DialLine>[
          for (final _DialLine line in widget.lines)
            if (!line.above) line,
        ];
        final strengthNameCentered = !widget.showClock && centered.length >= 2;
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
              strengthNameCentered
                  ? CustomMultiChildLayout(
                      delegate: _NameCenteredDelegate(),
                      children: <Widget>[
                        if (top.isNotEmpty)
                          LayoutId(
                            id: _NameCenteredDelegate.topId,
                            child: _dialLineFace(top.first, size, title: false),
                          ),
                        LayoutId(
                          id: _NameCenteredDelegate.nameId,
                          child: _dialLineFace(
                            centered.first,
                            size,
                            title: true,
                            circleCenter: 0,
                          ),
                        ),
                        LayoutId(
                          id: _NameCenteredDelegate.captionId,
                          child: _dialLineFace(centered[1], size, title: false),
                        ),
                      ],
                    )
                  : awaitingStart
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onStartOrPause,
                      child: Center(
                        child: _InsideRingText(
                          text: context.l10n.tapToStart.toUpperCase(),
                          style: _nextLiftStyle(timeColor),
                          ring: size,
                          wide: true,
                          circleCenter: 0,
                        ),
                      ),
                    )
                  : _RingColumn(
                      slots: _dialSlots(
                        lines: widget.lines,
                        ring: size,
                        showClock: widget.showClock,
                        clock: widget.showClock
                            ? FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _minuteClock(timer.shown(DateTime.now())),
                                  style: _timeStyle.copyWith(color: timeColor),
                                ),
                              )
                            : null,
                      ),
                    ),
            ],
          ),
        );
        return Column(
          children: <Widget>[
            SizedBox(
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
                  if (widget.mark != null && side > 0)
                    Positioned(
                      right: 0,
                      top: 4,
                      width: math.max(side, 132),
                      child: Align(
                        alignment: Alignment.topRight,
                        child: widget.mark,
                      ),
                    ),
                  if (widget.lowerMark != null && side > 0)
                    Positioned(
                      right: 0,
                      bottom: 4,
                      width: math.max(side, 132),
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: widget.lowerMark,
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
    super.key,
  });

  final HeartRateMonitorState heart;
  final HeartRateZoneScale zones;
  final DateTime chartFrom;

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
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Icon(Icons.favorite, color: AppPalette.of(context).rest, size: 22),
        const SizedBox(height: 6),
        Text(bpm == null ? '--' : '$bpm', style: _bpmStyle),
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

const TextStyle _timeStyle = TextStyle(
  fontFamily: AppFonts.display,
  fontSize: 88,
  height: 1,
  fontWeight: FontWeight.w700,
  letterSpacing: -1.76,
  fontVariations: <FontVariation>[FontVariation('wght', 700)],
  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
);

TextStyle _dialLineStyle(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    fontVariations: const <FontVariation>[FontVariation('wght', 700)],
    color: color,
  );
}

TextStyle _nextLiftStyle(Color color, {double size = 30}) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    height: (size + 4) / size,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    fontVariations: const <FontVariation>[FontVariation('wght', 700)],
    color: color,
  );
}

/// Set handoff under the clock: the word and numbers stay type, the arrow
/// is drawn so it sits on the vertical center of the digits.
class _SetHandoff extends StatelessWidget {
  const _SetHandoff({
    required this.from,
    required this.to,
    required this.color,
  });

  final int from;
  final int to;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.strengthSetArrow(from, to).toUpperCase();
    final parts = label.split('→');
    final before = parts.first.trim();
    final after = parts.length > 1 ? parts.last.trim() : '';
    final style = _nextLiftStyle(color);
    final forward = Directionality.of(context) == TextDirection.ltr;
    // Oswald lining figures sit on the baseline and rise to the cap height.
    // The line box is taller than that, so the arrow is shifted onto the digits.
    final capHeight = (style.fontSize ?? 30) * 0.81;
    final direction = Directionality.of(context);
    final probe = TextPainter(
      text: TextSpan(text: '1', style: style),
      textDirection: direction,
    )..layout();
    final line = probe.computeLineMetrics().single;
    final shift = line.baseline - capHeight / 2 - line.height / 2;
    probe.dispose();
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Text(before, style: style),
        const SizedBox(width: 10),
        Transform.translate(
          offset: Offset(0, shift),
          child: Transform.flip(
            flipX: !forward,
            child: CustomPaint(
              size: Size(32, capHeight),
              painter: _SetArrowPainter(color),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(after, style: style),
      ],
    );
  }
}

/// Filled arrow, symmetric around its vertical middle.
class _SetArrowPainter extends CustomPainter {
  const _SetArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    const shaft = 3.5;
    const head = 12.0;
    const headHalf = 8.0;
    final tip = size.width;
    final neck = tip - head;
    final path = Path()
      ..moveTo(0, mid - shaft / 2)
      ..lineTo(neck, mid - shaft / 2)
      ..lineTo(neck, mid - headHalf)
      ..lineTo(tip, mid)
      ..lineTo(neck, mid + headHalf)
      ..lineTo(neck, mid + shaft / 2)
      ..lineTo(0, mid + shaft / 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SetArrowPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Scales one dial child so it stays inside the ring on a single line.
class _InsideRingChild extends StatelessWidget {
  const _InsideRingChild({required this.ring, required this.child});

  final double ring;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final limit = _ringChord(ring);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final room = math.min(limit, constraints.maxWidth);
        return SizedBox(
          width: room,
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        );
      },
    );
  }
}

/// A large dial label. It stays on at most two lines in every language, and
/// shrinks when a line would otherwise break again.
class _InsideRingText extends StatelessWidget {
  const _InsideRingText({
    required this.text,
    required this.style,
    required this.ring,
    this.wide = false,
    this.lowerHalf = false,
    this.circleCenter,
  });

  final String text;
  final TextStyle style;
  final double ring;
  final bool wide;

  /// The label sits under the clock, where the circle gets narrower.
  final bool lowerHalf;

  /// Distance from the ring center to this label's center. When set, the
  /// label keeps the default size and shrinks only to stay inside the circle.
  final double? circleCenter;

  @override
  Widget build(BuildContext context) {
    final limit = _ringChord(ring);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        var available = wide
            ? constraints.maxWidth
            : math.min(limit, constraints.maxWidth);
        if (!available.isFinite || available <= 0) {
          available = 160;
        }
        final direction = Directionality.of(context);
        final String plain = text.replaceAll('\n', ' ');
        final bool oneWord = !plain.contains(RegExp(r'\s'));
        final String shown = _dialShownText(
          plain: plain,
          style: style,
          direction: direction,
          available: available,
          lowerHalf: lowerHalf,
        );
        final double natural = _widthForTwoLines(
          shown,
          style,
          direction,
          available,
        );
        var room = available;
        final double? orbit = circleCenter;
        if (orbit != null) {
          final double lineHeight =
              (style.fontSize ?? 30) * (style.height ?? 1);
          final int lineCount = shown.split('\n').length.clamp(1, 2);
          final double scale = _scaleInsideCircle(
            radius: ring / 2 - 8,
            centerOffset: orbit,
            width: natural,
            height: lineHeight * lineCount,
          );
          room = natural * scale;
        }
        final double box = natural > room ? room : natural;
        return SizedBox(
          width: math.max(box, 1),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: math.max(natural, 1),
              child: Text(
                shown,
                textAlign: TextAlign.center,
                maxLines: oneWord ? 1 : 2,
                softWrap: !oneWord,
                style: style,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Picks one or two lines for a dial title. Lower-half labels use
/// [_longerLineFirst] so the shorter tail sits where the ring is narrower.
String _dialShownText({
  required String plain,
  required TextStyle style,
  required TextDirection direction,
  required double available,
  required bool lowerHalf,
}) {
  final List<String> words = plain
      .split(RegExp(r'\s+'))
      .where((String word) => word.isNotEmpty)
      .toList();
  if (words.length < 2) {
    return plain;
  }
  final painter = TextPainter(
    text: TextSpan(text: plain, style: style),
    textDirection: direction,
    maxLines: 1,
  )..layout();
  final double oneLine = painter.width;
  painter.dispose();
  if (oneLine <= available) {
    return plain;
  }
  if (lowerHalf) {
    return _longerLineFirst(plain, style, direction);
  }
  return plain;
}

/// Breaks [text] into two lines without changing the word order.
///
/// The first line keeps taking the next word until it is at least as wide as
/// what remains. That leaves the shorter tail on the second line, where the
/// circle is narrower. "DIPY SO ZÁŤAŽOU" becomes "DIPY SO" / "ZÁŤAŽOU".
String _longerLineFirst(String text, TextStyle style, TextDirection direction) {
  final List<String> words = text
      .split(RegExp(r'\s+'))
      .where((String word) => word.isNotEmpty)
      .toList();
  if (words.length < 2) {
    return text;
  }
  double widthOf(String value) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final double width = painter.width;
    painter.dispose();
    return width;
  }

  var split = words.length - 1;
  for (var count = 1; count < words.length; count++) {
    final double head = widthOf(words.take(count).join(' '));
    final double tail = widthOf(words.skip(count).join(' '));
    if (head >= tail) {
      split = count;
      break;
    }
  }
  return '${words.take(split).join(' ')}\n${words.skip(split).join(' ')}';
}

/// Width of [text] at the default size. A single line that does not fit [room]
/// wraps onto two lines when that still fits; otherwise the result is wider
/// than [room] and the label scales down.
double _widthForTwoLines(
  String text,
  TextStyle style,
  TextDirection direction,
  double room,
) {
  double measure(String value) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final double width = painter.width;
    painter.dispose();
    return width;
  }

  bool overflows(double width) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: direction,
      maxLines: 2,
    )..layout(maxWidth: width);
    final overflow = painter.didExceedMaxLines;
    painter.dispose();
    return overflow;
  }

  final List<String> words = text
      .split(RegExp(r'\s+'))
      .where((String word) => word.isNotEmpty)
      .toList();
  if (words.length <= 1) {
    return math.max(measure(text.replaceAll('\n', '')), 1);
  }
  final List<String> parts = text.split('\n');
  if (parts.length >= 2) {
    var widest = 0.0;
    for (final String part in parts) {
      widest = math.max(widest, measure(part));
    }
    return math.max(widest, 1);
  }
  final double oneLine = measure(text);
  if (oneLine <= room) {
    return math.max(oneLine, 1);
  }
  var low = room;
  var high = math.max(oneLine, room);
  if (!overflows(high)) {
    for (var step = 0; step < 12; step++) {
      final double mid = (low + high) / 2;
      if (overflows(mid)) {
        low = mid;
      } else {
        high = mid;
      }
    }
  }
  return math.max(high, 1);
}

/// Largest scale at which a label of [width] by [height], centered [centerOffset]
/// below the ring center, stays inside the circle.
double _scaleInsideCircle({
  required double radius,
  required double centerOffset,
  required double width,
  required double height,
}) {
  double widthAt(double dy) {
    final double distance = dy.abs();
    if (distance >= radius) {
      return 0;
    }
    return 2 * math.sqrt(radius * radius - distance * distance);
  }

  bool fits(double scale) {
    final double boxWidth = width * scale + 10;
    final double boxHeight = height * scale;
    final double top = centerOffset - boxHeight / 2;
    final double bottom = centerOffset + boxHeight / 2;
    return boxWidth <= widthAt(top) && boxWidth <= widthAt(bottom);
  }

  if (fits(1)) {
    return 1;
  }
  var low = 0.35;
  var high = 1.0;
  for (var step = 0; step < 14; step++) {
    final double mid = (low + high) / 2;
    if (fits(mid)) {
      low = mid;
    } else {
      high = mid;
    }
  }
  return low;
}

/// Width inside the ring where the name sits, under the clock.
double _ringChord(double ring) {
  final radius = math.max(ring / 2 - 18, 28.0);
  const fromCenter = 72.0;
  final distance = math.min(fromCenter, radius - 12);
  final half = math.sqrt(radius * radius - distance * distance);
  return math.max(half * 2, 72);
}

TextStyle _dialTitleStyle(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 32,
    height: 36 / 32,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.64,
    fontVariations: const <FontVariation>[FontVariation('wght', 700)],
    color: color,
  );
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

const TextStyle _bpmStyle = TextStyle(
  fontFamily: AppFonts.display,
  fontSize: 32,
  height: 1,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.28,
  fontVariations: <FontVariation>[FontVariation('wght', 700)],
  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
);
