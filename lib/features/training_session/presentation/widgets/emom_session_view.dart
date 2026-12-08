import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/exercise_figure.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/cardio_modality_name.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/session_chart_frame.dart';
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
    this.strengthPlan,
    this.cardioModality,
    this.kind = TrainingKind.emom,
    this.target,
    required this.heart,
    required this.onStartOrPause,
    required this.onReset,
    this.onDoneSet,
    this.onSkipRest,
    required this.chartFrom,
    super.key,
  });

  final AdvancedTimer timer;
  final EmomPlan? plan;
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
                      strengthPlan: strengthPlan,
                      kind: kind,
                      target: target,
                      heart: heart,
                      chartFrom: chartFrom,
                      onStartOrPause: onStartOrPause,
                      onReset: onReset,
                      onSkipRest: onSkipRest,
                    )
                  : _WorkPhase(
                      timer: timer,
                      plan: plan,
                      strengthPlan: strengthPlan,
                      cardioModality: cardioModality,
                      kind: kind,
                      target: target,
                      heart: heart,
                      chartFrom: chartFrom,
                      onStartOrPause: onStartOrPause,
                      onReset: onReset,
                      onDoneSet: onDoneSet,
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
    required this.strengthPlan,
    required this.cardioModality,
    required this.kind,
    required this.target,
    required this.heart,
    required this.chartFrom,
    required this.onStartOrPause,
    required this.onReset,
    required this.onDoneSet,
  });

  final AdvancedTimer timer;
  final EmomPlan? plan;
  final StrengthPlan? strengthPlan;
  final CardioModality? cardioModality;
  final TrainingKind kind;
  final Duration? target;
  final HeartRateMonitorState heart;
  final DateTime chartFrom;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;
  final VoidCallback? onDoneSet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(heartRateZonesProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: <Widget>[
        Center(
          child: SessionTelemetryChip(
            deviceName: heart is HeartRateMonitorLive
                ? (heart as HeartRateMonitorLive).device.name
                : null,
            onTap: heart is HeartRateMonitorLive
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
            strengthPlan,
            cardioModality,
            kind,
          ),
          running: timer.running,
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
          athlete: _sessionMove(kind, plan, strengthPlan, timer),
          athleteColor: _figureColor(
            context,
            kind,
            plan,
            emomFallback: AppPalette.of(context).amber,
          ),
          mark: _dialMark(timer, kind, target),
        ),
        const SizedBox(height: 16),
        SessionHeartCard(heart: heart, zones: zones, chartFrom: chartFrom),
      ],
    );
  }
}

List<_DialLine> _workLines(
  BuildContext context,
  AdvancedTimer timer,
  EmomPlan? plan,
  StrengthPlan? strengthPlan,
  CardioModality? cardioModality,
  TrainingKind kind,
) {
  final l10n = context.l10n;
  final accent = _timerPhaseColor(AppPalette.of(context), timer);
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
      _DialLine(
        _activeLine(context, timer, plan, strengthPlan, cardioModality, kind),
        accent,
        large: true,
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

/// Active work is red, rest and easy pace are green, the opening countdown
/// is orange. The clock digits stay on their own color.
Color _timerPhaseColor(AppPalette palette, AdvancedTimer timer) {
  if (timer.cardioCooldown || timer.standardCooldown) {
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
  final move = _standardMove(kind, timer.round);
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
  if (timer.segment != TimerSegment.ready &&
      timer.segment != TimerSegment.work) {
    return null;
  }
  return context.l10n.doneSet.toUpperCase();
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

Color _figureColor(
  BuildContext context,
  TrainingKind kind,
  EmomPlan? plan, {
  required Color emomFallback,
}) {
  if (kind == TrainingKind.emom) {
    if (plan == null) {
      return emomFallback;
    }
    return protocolMarkColor(plan.level.kind, AppPalette.of(context));
  }
  return protocolMarkColor(kind, AppPalette.of(context));
}

StandardMove? _sessionMove(
  TrainingKind kind,
  EmomPlan? plan,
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
  return _standardMove(kind, timer.round);
}

/// The set now underway, counted across every lift. Rest keeps the set that
/// just finished, and the next set steps the corner up when that rest ends.
int _strengthSetsDone(AdvancedTimer timer) {
  final before = (timer.exercise - 1) * timer.rounds;
  return before + timer.round;
}

StandardMove? _standardMove(TrainingKind kind, int round) {
  final StandardLevel? level = switch (kind) {
    TrainingKind.gold => StandardLevel.gold,
    TrainingKind.silver => StandardLevel.silver,
    TrainingKind.bronze => StandardLevel.bronze,
    _ => null,
  };
  if (level == null) {
    return null;
  }
  final moves = level.moves;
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
    required this.strengthPlan,
    required this.kind,
    required this.target,
    required this.heart,
    required this.chartFrom,
    required this.onStartOrPause,
    required this.onReset,
    required this.onSkipRest,
  });

  final AdvancedTimer timer;
  final EmomPlan? plan;
  final StrengthPlan? strengthPlan;
  final TrainingKind kind;
  final Duration? target;
  final HeartRateMonitorState heart;
  final DateTime chartFrom;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;
  final VoidCallback? onSkipRest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(heartRateZonesProvider);
    final betweenExercises =
        kind == TrainingKind.strength && timer.strengthBetweenExercises;
    final cooldown = kind == TrainingKind.strength && timer.strengthCooldown;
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
    final nextLift = betweenExercises
        ? _nextStrengthLift(context, timer, strengthPlan)
        : null;
    final setArrow = !cooldown && nextLift == null;
    final nextMove = betweenExercises
        ? strengthPlan?.moveAt(timer.exercise + 1)
        : null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: <Widget>[
        Center(
          child: SessionTelemetryChip(
            deviceName: heart is HeartRateMonitorLive
                ? (heart as HeartRateMonitorLive).device.name
                : null,
            onTap: heart is HeartRateMonitorLive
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
                  _DialLine(
                    cooldown
                        ? l10n.strengthCooldown.toUpperCase()
                        : (nextLift ?? ''),
                    phaseInk,
                    large: true,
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
              : kind == TrainingKind.gold ||
                    kind == TrainingKind.silver ||
                    kind == TrainingKind.bronze
              ? <_DialLine>[
                  _DialLine(
                    timer.standardCooldown
                        ? l10n.strengthCooldown.toUpperCase()
                        : l10n.rest.toUpperCase(),
                    phaseInk,
                    large: true,
                  ),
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
          athlete: nextMove ?? _sessionMove(kind, plan, strengthPlan, timer),
          athleteColor: _figureColor(
            context,
            kind,
            plan,
            emomFallback: phaseInk,
          ),
          mark: _dialMark(timer, kind, target),
        ),
        const SizedBox(height: 16),
        SessionHeartCard(heart: heart, zones: zones, chartFrom: chartFrom),
        const SizedBox(height: 12),
        const _CoachCue(),
      ],
    );
  }
}

Widget? _dialMark(AdvancedTimer timer, TrainingKind kind, Duration? target) {
  if (kind == TrainingKind.lightCardio) {
    if (target == null || target <= Duration.zero) {
      return null;
    }
    return _TargetMark(duration: target);
  }
  return _SessionMark(timer: timer, kind: kind);
}

/// Chosen light-cardio length, top right of the ring.
class _TargetMark extends StatelessWidget {
  const _TargetMark({required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final numberColor = palette.brightness == Brightness.dark
        ? const Color(0xFFFFFFFF)
        : palette.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          context.l10n.durationLabel.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _captionStyle,
        ),
        Text(
          _minuteClock(duration),
          maxLines: 1,
          style: _bpmStyle.copyWith(color: numberColor),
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
    final palette = AppPalette.of(context);
    final numberColor = palette.brightness == Brightness.dark
        ? const Color(0xFFFFFFFF)
        : palette.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _captionStyle,
        ),
        Text(
          '$done / $total',
          maxLines: 1,
          style: _bpmStyle.copyWith(color: numberColor),
        ),
      ],
    );
  }
}

class _DialLine {
  const _DialLine(this.text, this.color, {this.large = false, this.child});

  final String text;
  final Color color;

  /// Same size as the next-lift caption under the clock.
  final bool large;

  /// Replaces [text]. Used for the drawn arrow between strength sets.
  final Widget? child;
}

class _PhaseDial extends StatefulWidget {
  const _PhaseDial({
    required this.timer,
    required this.color,
    required this.lines,
    required this.running,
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
    this.showClock = true,
  });

  final AdvancedTimer timer;
  final Color color;
  final List<_DialLine> lines;
  final bool running;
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
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.lines.any((_DialLine line) => line.large)
                      ? 16
                      : 36,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width:
                        size -
                        (widget.lines.any((_DialLine line) => line.large)
                            ? 32
                            : 72),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (widget.showClock)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _minuteClock(timer.shown(DateTime.now())),
                              style: _timeStyle.copyWith(color: timeColor),
                            ),
                          ),
                        for (
                          var index = 0;
                          index < widget.lines.length;
                          index++
                        ) ...<Widget>[
                          if (widget.showClock || index > 0)
                            SizedBox(height: widget.lines[index].large ? 8 : 2),
                          if (widget.lines[index].child != null)
                            _InsideRingChild(
                              ring: size,
                              child: widget.lines[index].child!,
                            )
                          else if (widget.lines[index].large)
                            _InsideRingText(
                              text: widget.lines[index].text,
                              style: _nextLiftStyle(widget.lines[index].color),
                              ring: size,
                            )
                          else
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.lines[index].text,
                                maxLines: 1,
                                style: !widget.showClock && index == 0
                                    ? _dialTitleStyle(widget.lines[index].color)
                                    : _dialLineStyle(widget.lines[index].color),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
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
                  if (widget.athlete != null && side > 8)
                    Positioned(
                      left: 0,
                      bottom: 4,
                      width: side,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: ExerciseFigure(
                          key: ValueKey<StandardMove>(widget.athlete!),
                          color: widget.athleteColor ?? widget.color,
                          moves: <StandardMove>[widget.athlete!],
                          width: side - 4,
                          height: (side - 4) * 132 / 120,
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
  const SessionTelemetryChip({required this.deviceName, this.onTap, super.key});

  final String? deviceName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final connected = deviceName != null && deviceName!.trim().isNotEmpty;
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
    final live = heart is HeartRateMonitorLive ? heart : null;
    final samples = _samplesSince(live?.session.chartSamples, chartFrom);
    final latest = live?.session.latest;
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
                    child: live == null
                        ? _ChartStrapPrompt(
                            zones: zones,
                            chartHeight: chartHeight,
                          )
                        : ColoredBox(
                            color: palette.canvas,
                            child: HeartRateChart(
                              samples: samples,
                              zones: zones,
                              startedAt: chartFrom,
                              chartHeight: chartHeight,
                            ),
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
  const _ChartStrapPrompt({required this.zones, required this.chartHeight});

  final HeartRateZoneScale zones;
  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        IgnorePointer(
          child: HeartRateChart(
            samples: const <HeartRateMeasurement>[],
            zones: zones,
            style: HeartRateChartStyle.mask,
            chartHeight: chartHeight,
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
    final live = heart is HeartRateMonitorLive
        ? heart as HeartRateMonitorLive
        : null;
    final latest = live?.session.latest;
    final bpm = latest != null && !latest.timestamp.isBefore(chartFrom)
        ? latest.bpm
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.favorite, color: AppPalette.of(context).rest, size: 22),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(bpm == null ? '--' : '$bpm', style: _bpmStyle),
              const SizedBox(width: 4),
              Text(context.l10n.bpm, style: _stripStyle),
            ],
          ),
        ),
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

TextStyle _nextLiftStyle(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 30,
    height: 34 / 30,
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

/// A large dial label. It stays one line while it fits the circle, and wraps
/// once a line would meet the ring.
class _InsideRingText extends StatelessWidget {
  const _InsideRingText({
    required this.text,
    required this.style,
    required this.ring,
  });

  final String text;
  final TextStyle style;
  final double ring;

  @override
  Widget build(BuildContext context) {
    final limit = _ringChord(ring);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final room = math.min(limit, constraints.maxWidth);
        final direction = Directionality.of(context);
        final full = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: direction,
          maxLines: 1,
        )..layout();
        var longest = 0.0;
        for (final word in text.split(RegExp(r'[\s\n]+'))) {
          if (word.isEmpty) {
            continue;
          }
          final painter = TextPainter(
            text: TextSpan(text: word, style: style),
            textDirection: direction,
            maxLines: 1,
          )..layout();
          longest = math.max(longest, painter.width);
          painter.dispose();
        }
        final fits = !text.contains('\n') && full.width <= room;
        full.dispose();
        final wrapWidth = fits ? room : math.max(longest, room);
        return SizedBox(
          width: room,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: wrapWidth,
              child: Text(text, textAlign: TextAlign.center, style: style),
            ),
          ),
        );
      },
    );
  }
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
