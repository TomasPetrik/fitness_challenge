import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/wall_clock.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// The minute after a Speed Fit attempt. The result is stopped and saved, the
/// pulse is still measured.
class SpeedFitRecovery extends StatelessWidget {
  const SpeedFitRecovery({
    required this.title,
    required this.time,
    required this.endsAt,
    required this.heart,
    required this.zones,
    required this.chartFrom,
    required this.onBack,
    required this.onSkip,
    super.key,
  });

  final String title;

  /// Result of the attempt.
  final Duration time;
  final DateTime endsAt;
  final HeartRateMonitorState heart;
  final HeartRateZoneScale zones;
  final DateTime chartFrom;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(
        darkTitle: title,
        showCrest: false,
        showProfile: false,
        onBack: onBack,
      ),
      body: ListView(
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 16),
        ),
        children: <Widget>[
          const SizedBox(height: 8),
          Text(
            speedFitClock(time),
            textAlign: TextAlign.center,
            style: text.displayLarge,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.speedFitRecoveryHint,
            textAlign: TextAlign.center,
            style: text.bodyLarge,
          ),
          const SizedBox(height: 24),
          SprintStage(
            readout: SessionHeartReadout(
              heart: heart,
              zones: zones,
              chartFrom: chartFrom,
            ),
            button: WallClock(
              active: true,
              builder: (BuildContext context, DateTime now) =>
                  _Countdown(left: endsAt.difference(now)),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: onSkip,
              child: Text(l10n.speedFitRecoverySkip),
            ),
          ),
          const SizedBox(height: 8),
          SessionHeartCard(heart: heart, zones: zones, chartFrom: chartFrom),
        ],
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.left});

  final Duration left;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final double seconds = math.max(0, left.inMilliseconds / 1000);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(5),
          child: CircularProgressIndicator(
            value: (seconds / recoveryLength.inSeconds).clamp(0.0, 1.0),
            strokeWidth: 10,
            strokeCap: StrokeCap.round,
            color: palette.zone2,
            backgroundColor: palette.surfaceHigh,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(32),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '${seconds.ceil()}',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 80,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: palette.onSurface,
                  ),
                ),
                Text(
                  context.l10n.speedFitRecovery.toUpperCase(),
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Start circle with the heart readout in the same corner as on EMOM.
class SprintStage extends StatelessWidget {
  const SprintStage({required this.readout, required this.button, super.key});

  final Widget readout;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final diameter = math.min(
          MediaQuery.sizeOf(context).width * 3 / 5,
          constraints.maxWidth,
        );
        final side = (constraints.maxWidth - diameter) / 2;
        return SizedBox(
          width: constraints.maxWidth,
          height: diameter,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(width: diameter, height: diameter, child: button),
              if (side > 8)
                Positioned(
                  left: 0,
                  top: 4,
                  width: side,
                  child: Align(alignment: Alignment.topRight, child: readout),
                ),
            ],
          ),
        );
      },
    );
  }
}
