import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_export_menu.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_reps_form.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Live EMOM screen: an amber work dial, and a red rest card with heart rate.
class EmomSessionView extends ConsumerWidget {
  const EmomSessionView({
    required this.timer,
    required this.heart,
    required this.finished,
    required this.onStartOrPause,
    required this.onReset,
    required this.onSaveReps,
    required this.onBack,
    required this.onProfile,
    required this.chartFrom,
    super.key,
  });

  final AdvancedTimer timer;
  final HeartRateMonitorState heart;
  final TrainingSessionFinished? finished;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;
  final Future<void> Function(List<int?> reps) onSaveReps;
  final VoidCallback onBack;
  final VoidCallback onProfile;

  /// Heart-rate samples before this instant belong to an earlier session.
  final DateTime chartFrom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resting = timer.segment == TimerSegment.rest;
    return ColoredBox(
      color: AppPalette.of(context).canvas,
      child: Column(
        children: <Widget>[
          _EmomHeader(finished: finished, onBack: onBack, onProfile: onProfile),
          Expanded(
            child: resting
                ? _RestPhase(
                    timer: timer,
                    heart: heart,
                    chartFrom: chartFrom,
                    onStartOrPause: onStartOrPause,
                    onReset: onReset,
                  )
                : _WorkPhase(
                    timer: timer,
                    heart: heart,
                    finished: finished,
                    chartFrom: chartFrom,
                    onStartOrPause: onStartOrPause,
                    onReset: onReset,
                    onSaveReps: onSaveReps,
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmomHeader extends StatelessWidget {
  const _EmomHeader({
    required this.finished,
    required this.onBack,
    required this.onProfile,
  });

  final TrainingSessionFinished? finished;
  final VoidCallback onBack;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final recorded = finished != null && finished!.samples.isNotEmpty;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).canvas.withValues(alpha: 0.92),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 8,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: SizedBox(
          height: 64,
          child: Row(
            children: <Widget>[
              IconButton(
                tooltip: context.l10n.back,
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back),
              ),
              Expanded(
                child: Text(
                  'EMOM',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 18,
                    height: 24 / 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.36,
                    fontVariations: <FontVariation>[FontVariation('wght', 600)],
                    color: AppPalette.of(context).onSurface,
                  ),
                ),
              ),
              if (recorded)
                TrainingExportMenu(
                  training: SavedTraining.recorded(
                    startedAt: finished!.startedAt,
                    endedAt: finished!.endedAt,
                    samples: finished!.samples,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: AppBarProfileButton(onPressed: onProfile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkPhase extends ConsumerWidget {
  const _WorkPhase({
    required this.timer,
    required this.heart,
    required this.finished,
    required this.chartFrom,
    required this.onStartOrPause,
    required this.onReset,
    required this.onSaveReps,
  });

  final AdvancedTimer timer;
  final HeartRateMonitorState heart;
  final TrainingSessionFinished? finished;
  final DateTime chartFrom;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;
  final Future<void> Function(List<int?> reps) onSaveReps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(heartRateZonesProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: <Widget>[
        Center(
          child: _TelemetryChip(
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
          label: _workLabel(context.l10n, timer),
          color: AppPalette.of(context).amber,
          running: timer.running,
          idleLabel: context.l10n.start.toUpperCase(),
          onStartOrPause: onStartOrPause,
          onReset: onReset,
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: context.l10n
                    .emomExerciseOf(timer.exercise, timer.exerciseCount)
                    .toUpperCase(),
                style: _metaStyle.copyWith(color: AppPalette.of(context).gold),
              ),
              const TextSpan(text: '  ·  ', style: _metaStyle),
              TextSpan(
                text: context.l10n
                    .emomRoundOf(timer.round, timer.emomsPerExercise)
                    .toUpperCase(),
                style: _metaStyle,
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppPalette.of(context).amber,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                context.l10n.workIntervalEffort.toUpperCase(),
                textAlign: TextAlign.center,
                style: _captionStyle,
              ),
            ),
          ],
        ),
        if (finished == null) ...<Widget>[
          const SizedBox(height: 16),
          _HeartCard(
            heart: heart,
            zones: zones,
            nextExercise: timer.exercise,
            chartFrom: chartFrom,
          ),
        ],
        if (timer.canEdit) ...<Widget>[
          const SizedBox(height: 20),
          _SetupCard(timer: timer),
        ],
        if (finished != null) ...<Widget>[
          const SizedBox(height: 20),
          Text(
            context.l10n.trainingFinished,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(context.l10n.timeValue(timerClock(finished!.duration))),
          const SizedBox(height: 12),
          TrainingSummaryChart(
            samples: finished!.samples,
            zones: ref.watch(heartRateZonesProvider),
            startedAt: finished!.startedAt,
            endedAt: finished!.endedAt,
          ),
          if (finished!.exerciseCount > 0) ...<Widget>[
            const SizedBox(height: 16),
            ExerciseRepsForm(
              exerciseCount: finished!.exerciseCount,
              onSave: onSaveReps,
            ),
          ],
        ],
      ],
    );
  }
}

String _workLabel(AppLocalizations l10n, AdvancedTimer timer) {
  return switch (timer.segment) {
    TimerSegment.intro => l10n.preparation.toUpperCase(),
    TimerSegment.finished => l10n.phaseFinished.toUpperCase(),
    _ => l10n.seriesWork.toUpperCase(),
  };
}

class _RestPhase extends ConsumerWidget {
  const _RestPhase({
    required this.timer,
    required this.heart,
    required this.chartFrom,
    required this.onStartOrPause,
    required this.onReset,
  });

  final AdvancedTimer timer;
  final HeartRateMonitorState heart;
  final DateTime chartFrom;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(heartRateZonesProvider);
    final nextExercise = timer.exercise + 1;
    final totalMinutes = timer.exerciseCount * timer.emomsPerExercise;
    final doneMinutes = timer.exercise * timer.emomsPerExercise;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: <Widget>[
        _StatusStrip(done: doneMinutes, total: totalMinutes),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppPalette.of(context).surfaceLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: <Widget>[
                _PhaseDial(
                  timer: timer,
                  label: context.l10n.restPhase.toUpperCase(),
                  color: AppPalette.of(context).rest,
                  running: timer.running,
                  idleLabel: context.l10n.continueLabel.toUpperCase(),
                  onStartOrPause: onStartOrPause,
                  onReset: onReset,
                  diameter: 256,
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.pauseAfterExercise(timer.exercise).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: _metaStyle,
                ),
                if (nextExercise <= timer.exerciseCount) ...<Widget>[
                  const SizedBox(height: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppPalette.of(context).surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        context.l10n
                            .prepareExercise(nextExercise)
                            .toUpperCase(),
                        textAlign: TextAlign.center,
                        style: _captionStyle.copyWith(
                          color: AppPalette.of(context).gold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _HeartCard(
          heart: heart,
          zones: zones,
          nextExercise: nextExercise,
          chartFrom: chartFrom,
        ),
        const SizedBox(height: 12),
        const _CoachCue(),
      ],
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surfaceLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox(
        height: 44,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppPalette.of(context).rest,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.restPhaseTitle.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _stripStyle,
                ),
              ),
              Text(context.l10n.roundLabel.toUpperCase(), style: _captionStyle),
              const SizedBox(width: 6),
              Text(
                '${_two(done)} / ${_two(total)}',
                style: _metaStyle.copyWith(color: AppPalette.of(context).rest),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhaseDial extends StatefulWidget {
  const _PhaseDial({
    required this.timer,
    required this.label,
    required this.color,
    required this.running,
    required this.idleLabel,
    required this.onStartOrPause,
    required this.onReset,
    this.diameter,
  });

  final AdvancedTimer timer;
  final String label;
  final Color color;
  final bool running;
  final String idleLabel;
  final VoidCallback onStartOrPause;
  final VoidCallback onReset;
  final double? diameter;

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
    final width = MediaQuery.sizeOf(context).width;
    final size = widget.diameter ?? (width * 0.68).clamp(220.0, 260.0);
    final actionFill = widget.running
        ? widget.color
        : AppPalette.of(context).surfaceBright;
    final actionInk = widget.running
        ? (widget.color == AppPalette.of(context).rest
              ? AppPalette.of(context).onRest
              : AppPalette.of(context).onAmber)
        : widget.color;
    final now = DateTime.now();
    return Center(
      child: SizedBox(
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
                  track: AppPalette.of(context).ringTrack,
                  frames: _frames,
                ),
                child: const SizedBox.expand(),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  widget.label,
                  style: _captionStyle.copyWith(color: widget.color),
                ),
                const SizedBox(height: 2),
                Text(_minuteClock(timer.shown(now)), style: _timeStyle),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    _DialButton(
                      label: widget.running
                          ? context.l10n.pause.toUpperCase()
                          : widget.idleLabel,
                      icon: widget.running ? Icons.pause : Icons.play_arrow,
                      background: actionFill,
                      foreground: actionInk,
                      onPressed: widget.onStartOrPause,
                    ),
                    const SizedBox(width: 6),
                    _DialButton(
                      label: context.l10n.stop.toUpperCase(),
                      icon: widget.color == AppPalette.of(context).rest
                          ? Icons.restart_alt
                          : null,
                      background: AppPalette.of(context).surfaceHigh,
                      foreground: AppPalette.of(context).onSurfaceVariant,
                      onPressed: widget.onReset,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks the ring to repaint. Listeners paint; they do not rebuild the dial.
class _FramePulse extends ChangeNotifier {
  void ping() => notifyListeners();
}

class _DialButton extends StatelessWidget {
  const _DialButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        textStyle: _actionStyle,
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 16),
            const SizedBox(width: 2),
          ],
          Text(label),
        ],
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
    final radius = (size.shortestSide - stroke) / 2 - 6;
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

class _TelemetryChip extends StatelessWidget {
  const _TelemetryChip({required this.deviceName, this.onTap});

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

class _HeartCard extends StatelessWidget {
  const _HeartCard({
    required this.heart,
    required this.zones,
    required this.nextExercise,
    required this.chartFrom,
  });

  final HeartRateMonitorState heart;
  final HeartRateZoneScale zones;
  final int nextExercise;
  final DateTime chartFrom;

  @override
  Widget build(BuildContext context) {
    final live = heart is HeartRateMonitorLive
        ? heart as HeartRateMonitorLive
        : null;
    final samples = _samplesSince(live?.session.chartSamples, chartFrom);
    final latest = live?.session.latest;
    final bpm = latest != null && !latest.timestamp.isBefore(chartFrom)
        ? latest.bpm
        : null;
    final zone = bpm == null ? null : zones.zoneFor(bpm);
    final delta = _bpmDelta(samples);
    final target = zones.zones[1].upperBpm;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surfaceLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.favorite,
                  color: AppPalette.of(context).rest,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.l10n.currentHeartRate.toUpperCase(),
                    style: _captionStyle,
                  ),
                ),
                _StrapBeacon(
                  name: live?.device.name,
                  onFind: live == null
                      ? () => context.push('/heart-rate/devices')
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(bpm == null ? '--' : '$bpm', style: _bpmStyle),
                const SizedBox(width: 6),
                Text(context.l10n.bpm, style: _stripStyle),
                if (delta != null && delta != 0) ...<Widget>[
                  const SizedBox(width: 8),
                  _DeltaChip(delta: delta),
                ],
              ],
            ),
            const SizedBox(height: 12),
            _ZoneStrip(active: zone?.number),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ColoredBox(
                color: AppPalette.of(context).canvas,
                child: HeartRateChart(
                  samples: samples,
                  zones: zones,
                  startedAt: chartFrom,
                  chartHeight: 160,
                ),
              ),
            ),
            if (live == null) ...<Widget>[
              const SizedBox(height: 12),
              Text(context.l10n.connectStrapHint, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Center(
                child: FilledButton(
                  onPressed: () => context.push('/heart-rate/devices'),
                  child: Text(context.l10n.findStrap),
                ),
              ),
            ],
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppPalette.of(context).surface,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.flag,
                          size: 16,
                          color: AppPalette.of(context).gold,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            context.l10n
                                .startTarget(nextExercise)
                                .toUpperCase(),
                            style: _captionStyle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.startTargetZone(target).toUpperCase(),
                      textAlign: TextAlign.end,
                      style: _stripStyle.copyWith(
                        color: AppPalette.of(context).onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StrapBeacon extends StatelessWidget {
  const _StrapBeacon({required this.name, this.onFind});

  final String? name;
  final VoidCallback? onFind;

  @override
  Widget build(BuildContext context) {
    final connected = name != null && name!.trim().isNotEmpty;
    return Material(
      color: AppPalette.of(context).surface,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onFind,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
              Text(
                connected ? name!.trim() : context.l10n.findStrap.toUpperCase(),
                style: _captionStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.delta});

  final int delta;

  @override
  Widget build(BuildContext context) {
    final falling = delta < 0;
    final color = falling
        ? AppPalette.of(context).live
        : AppPalette.of(context).rest;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              falling ? Icons.trending_down : Icons.trending_up,
              size: 12,
              color: color,
            ),
            Text(
              context.l10n.bpmDelta('${falling ? '' : '+'}$delta'),
              style: _captionStyle.copyWith(color: color),
            ),
          ],
        ),
      ),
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

class _SetupCard extends ConsumerWidget {
  const _SetupCard({required this.timer});

  final AdvancedTimer timer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(advancedTimerProvider.notifier);
    final breakOn = timer.exerciseBreak > Duration.zero;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surfaceLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Column(
          children: <Widget>[
            _CountRow(
              label: context.l10n.exercises,
              value: '${timer.exerciseCount}',
              onDecrease: () =>
                  notifier.setExerciseCount(timer.exerciseCount - 1),
              onIncrease: () =>
                  notifier.setExerciseCount(timer.exerciseCount + 1),
            ),
            _CountRow(
              label: context.l10n.emomsPerExercise,
              value: '${timer.emomsPerExercise}',
              onDecrease: () =>
                  notifier.setEmomsPerExercise(timer.emomsPerExercise - 1),
              onIncrease: () =>
                  notifier.setEmomsPerExercise(timer.emomsPerExercise + 1),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              title: Text(context.l10n.breakBetweenExercises),
              value: breakOn,
              onChanged: (bool enabled) {
                notifier.setExerciseBreak(
                  enabled ? const Duration(seconds: 15) : Duration.zero,
                );
              },
            ),
            if (breakOn)
              _CountRow(
                label: context.l10n.breakLabel,
                value: timerClock(timer.exerciseBreak),
                onDecrease: () => notifier.setExerciseBreak(
                  timer.exerciseBreak - AdvancedTimer.step,
                ),
                onIncrease: () => notifier.setExerciseBreak(
                  timer.exerciseBreak + AdvancedTimer.step,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final String value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text('$label $value')),
        IconButton(onPressed: onDecrease, icon: const Icon(Icons.remove)),
        IconButton(onPressed: onIncrease, icon: const Icon(Icons.add)),
      ],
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

int? _bpmDelta(List<HeartRateMeasurement> samples) {
  if (samples.length < 2) {
    return null;
  }
  final latest = samples.last;
  final cutoff = latest.timestamp.subtract(const Duration(seconds: 12));
  HeartRateMeasurement? earlier;
  for (final sample in samples) {
    if (!sample.timestamp.isAfter(cutoff)) {
      earlier = sample;
    }
  }
  if (earlier == null) {
    return null;
  }
  return latest.bpm - earlier.bpm;
}

String _minuteClock(Duration duration) {
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

String _two(int value) => value.toString().padLeft(2, '0');

const TextStyle _timeStyle = TextStyle(
  fontFamily: AppFonts.display,
  fontSize: 64,
  height: 1,
  fontWeight: FontWeight.w700,
  letterSpacing: -1.28,
  fontVariations: <FontVariation>[FontVariation('wght', 700)],
  fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
);

const TextStyle _metaStyle = TextStyle(
  fontFamily: AppFonts.display,
  fontSize: 18,
  height: 24 / 18,
  fontWeight: FontWeight.w600,
  letterSpacing: 0.36,
  fontVariations: <FontVariation>[FontVariation('wght', 600)],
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

const TextStyle _actionStyle = TextStyle(
  fontFamily: AppFonts.display,
  fontSize: 12,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.7,
  fontVariations: <FontVariation>[FontVariation('wght', 700)],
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
