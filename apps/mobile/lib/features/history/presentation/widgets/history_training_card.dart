import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/hud_card.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/heart_rate_summary.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/presentation/training_name.dart';
import 'package:fitness_challenge/features/history/presentation/training_started_label.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_session/domain/energy_expenditure.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One saved training in the tactical HUD history feed (Stitch).
class HistoryTrainingCard extends ConsumerWidget {
  const HistoryTrainingCard({
    required this.training,
    required this.onTap,
    this.attempts = const <SavedTraining>[],
    super.key,
  });

  final SavedTraining training;

  /// Speed Fit attempts on this card, with [training] first. The numbers are
  /// for all of them together.
  final List<SavedTraining> attempts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final night = palette.brightness == Brightness.dark;
    final accent = protocolMarkColor(training.kind, palette);
    final zones = ref.watch(heartRateZonesProvider);
    final List<SavedTraining> parts = attempts.isEmpty
        ? <SavedTraining>[training]
        : attempts;
    final samples = <HeartRateMeasurement>[
      for (final SavedTraining part in parts) ...part.trainingSamples,
    ];
    final HeartRateSummary heart = heartRateSummary(samples);
    final shares = _zoneShares(samples, zones);
    final high = shares == null ? 0 : ((shares[3] + shares[4]) * 100).round();
    final athlete = switch (ref.watch(athleteProfileProvider)) {
      AthleteProfileReady(:final profile) => profile,
      _ => null,
    };
    int? calories;
    for (final SavedTraining part in parts) {
      final int? burned = caloriesForAthlete(
        athlete,
        kind: part.kind,
        samples: part.trainingSamples,
        startedAt: part.startedAt,
        endedAt: part.endedAt,
      );
      if (burned != null) {
        calories = (calories ?? 0) + burned;
      }
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: hudCardDecoration(accent: accent, night: night),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: <Widget>[
                          _ProtocolChip(
                            kind: training.kind,
                            label: trainingDisplayName(context.l10n, training).toUpperCase(),
                            night: night,
                          ),
                          if (attempts.isNotEmpty)
                            _ProtocolChip(
                              kind: training.kind,
                              label: '${attempts.length}x',
                              night: night,
                            ),
                          Text(
                            trainingStartedLabel(context, training.startedAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _chipCompanion(palette.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: palette.onSurfaceVariant.withValues(
                        alpha: night ? 0.75 : 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _TelemetryTray(
                  time: _duration(training.kind, parts),
                  average: heart.averageBpm,
                  max: heart.maxBpm,
                  calories: calories,
                  night: night,
                ),
                if (shares != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.historyLoad.toUpperCase(),
                          style: _loadLabel(palette.onSurfaceVariant),
                        ),
                      ),
                      if (high > 0)
                        Text(
                          l10n.historyHighZones(high),
                          style: _loadLabel(palette.amber),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _ZoneStrip(shares: shares, night: night, palette: palette),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Same chip treatment as protocol cards on the training tab.
class _ProtocolChip extends StatelessWidget {
  const _ProtocolChip({
    required this.kind,
    required this.label,
    required this.night,
  });

  final TrainingKind kind;
  final String label;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final color = protocolMarkColor(kind, AppPalette.of(context));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: night ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: color.withValues(alpha: night ? 0.45 : 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _chipLabel(color),
        ),
      ),
    );
  }
}

class _TelemetryTray extends StatelessWidget {
  const _TelemetryTray({
    required this.time,
    required this.average,
    required this.max,
    required this.calories,
    required this.night,
  });

  final String time;
  final int? average;
  final int? max;
  final int? calories;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final trayFill = night
        ? palette.shell.withValues(alpha: 0.7)
        : palette.shell.withValues(alpha: 0.65);
    final divider = night
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.05)
        : palette.outlineVariant;
    final cells = <_TrayCell>[
      _TrayCell(
        label: l10n.historyTime,
        value: time,
        valueColor: palette.onSurface,
      ),
      _TrayCell(
        label: l10n.historyAvgHeart,
        value: '${average ?? '--'}',
        unit: 'BPM',
        valueColor: palette.amber,
      ),
      _TrayCell(
        label: l10n.historyMax,
        value: '${max ?? '--'}',
        unit: 'BPM',
        valueColor: palette.rest,
        icon: Icons.favorite,
      ),
      if (calories != null)
        _TrayCell(
          label: l10n.historyCalories,
          value: '$calories',
          unit: 'kcal',
          valueColor: palette.onSurface,
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: trayFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: night
              ? const Color(0xFFFFFFFF).withValues(alpha: 0.05)
              : palette.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: IntrinsicHeight(
          child: Row(
            children: <Widget>[
              for (int i = 0; i < cells.length; i++)
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: i == 0
                          ? null
                          : Border(left: BorderSide(color: divider)),
                    ),
                    child: _TrayMetric(cell: cells[i], muted: palette.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrayCell {
  const _TrayCell({
    required this.label,
    required this.value,
    required this.valueColor,
    this.unit,
    this.icon,
  });

  final String label;
  final String value;
  final Color valueColor;
  final String? unit;
  final IconData? icon;
}

class _TrayMetric extends StatelessWidget {
  const _TrayMetric({required this.cell, required this.muted});

  final _TrayCell cell;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (cell.icon != null) ...<Widget>[
              Icon(cell.icon, size: 10, color: cell.valueColor),
              const SizedBox(width: 2),
            ],
            Flexible(
              child: Text(
                cell.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: _telemetryLabel(muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text.rich(
          TextSpan(
            text: cell.value,
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 18,
              height: 24 / 18,
              fontWeight: FontWeight.w600,
              color: cell.valueColor,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
            children: <InlineSpan>[
              if (cell.unit != null)
                TextSpan(
                  text: ' ${cell.unit}',
                  style: _telemetryUnit(muted),
                ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ZoneStrip extends StatelessWidget {
  const _ZoneStrip({
    required this.shares,
    required this.night,
    required this.palette,
  });

  final List<double> shares;
  final bool night;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final track = night ? palette.shell : palette.shell;
    final segments = <Widget>[];
    for (var index = 0; index < shares.length; index++) {
      if (shares[index] <= 0) {
        continue;
      }
      if (segments.isNotEmpty) {
        segments.add(const SizedBox(width: 2));
      }
      segments.add(
        Expanded(
          flex: (shares[index] * 1000).round().clamp(1, 1000),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 6,
              child: ColoredBox(
                color: palette.zone(index + 1).withValues(
                  alpha: night ? 0.85 : 1,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: ColoredBox(
        color: track,
        child: SizedBox(
          height: 6,
          child: Row(children: segments),
        ),
      ),
    );
  }
}

TextStyle _chipLabel(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: color,
  );
}

TextStyle _chipCompanion(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: color,
  );
}

TextStyle _loadLabel(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: color,
  );
}

TextStyle _telemetryLabel(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: color,
  );
}

TextStyle _telemetryUnit(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w400,
    color: color,
  );
}

String _duration(TrainingKind kind, List<SavedTraining> parts) {
  final Duration duration = parts.fold(
    Duration.zero,
    (Duration sum, SavedTraining part) => sum + part.duration,
  );
  if (kind == TrainingKind.speedFit) {
    return speedFitClock(duration);
  }
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$minutes:$seconds';
  }
  return '$minutes:$seconds';
}

/// Share of samples in zones 1–5, or null when none fall in a zone.
List<double>? _zoneShares(
  List<HeartRateMeasurement> samples,
  HeartRateZoneScale zones,
) {
  if (samples.isEmpty) {
    return null;
  }
  final counts = List<int>.filled(5, 0);
  var total = 0;
  for (final sample in samples) {
    final zone = zones.zoneFor(sample.bpm);
    if (zone == null) {
      continue;
    }
    counts[zone.number - 1] += 1;
    total += 1;
  }
  if (total == 0) {
    return null;
  }
  return <double>[for (final count in counts) count / total];
}