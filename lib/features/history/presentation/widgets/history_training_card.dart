import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/training_session/domain/energy_expenditure.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// One saved training, laid out like the history cards in the Stitch designs.
class HistoryTrainingCard extends ConsumerWidget {
  const HistoryTrainingCard({
    required this.training,
    required this.onTap,
    super.key,
  });

  final SavedTraining training;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final night = palette.brightness == Brightness.dark;
    final zones = ref.watch(heartRateZonesProvider);
    final shares = _zoneShares(training, zones);
    final high = shares == null ? 0 : ((shares[3] + shares[4]) * 100).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: night ? palette.surfaceLow : palette.surfaceLow,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          side: BorderSide(color: palette.outlineVariant),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              _KindBadge(kind: training.kind),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _when(
                                    context,
                                    training.startedAt,
                                  ).toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _label(palette.outline),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            training.name.toUpperCase(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppFonts.display,
                              fontSize: 18,
                              height: 24 / 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.36,
                              color: palette.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    night
                        ? Icon(
                            Icons.chevron_right,
                            color: palette.outline,
                            size: 20,
                          )
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              color: palette.surfaceHigh,
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.chevron_right,
                                color: palette.onSurfaceVariant,
                                size: 20,
                              ),
                            ),
                          ),
                  ],
                ),
                const SizedBox(height: 8),
                _Metrics(
                  time: _duration(training),
                  average: training.averageBpm,
                  max: training.maxBpm,
                  calories: caloriesForAthlete(
                    switch (ref.watch(athleteProfileProvider)) {
                      AthleteProfileReady(:final profile) => profile,
                      _ => null,
                    },
                    kind: training.kind,
                    samples: training.samples,
                    startedAt: training.startedAt,
                    endedAt: training.endedAt,
                  ),
                ),
                if (shares != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.historyLoad.toUpperCase(),
                          style: _label(palette.outline),
                        ),
                      ),
                      if (high > 0)
                        Text(
                          l10n.historyHighZones(high),
                          style: _label(palette.gold),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(99)),
                    child: SizedBox(
                      height: 8,
                      child: Row(
                        children: <Widget>[
                          for (var index = 0; index < shares.length; index++)
                            if (shares[index] > 0)
                              Expanded(
                                flex: (shares[index] * 1000).round().clamp(
                                  1,
                                  1000,
                                ),
                                child: ColoredBox(
                                  color: palette.zone(index + 1),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KindBadge extends StatelessWidget {
  const _KindBadge({required this.kind});

  final TrainingKind kind;

  @override
  Widget build(BuildContext context) {
    final color = protocolMarkColor(kind, AppPalette.of(context));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(_badge(kind), style: _label(color)),
      ),
    );
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics({
    required this.time,
    required this.average,
    required this.max,
    required this.calories,
  });

  final String time;
  final int? average;
  final int? max;
  final int? calories;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final night = palette.brightness == Brightness.dark;
    final cells = <Widget>[
      _Metric(
        label: l10n.historyTime,
        value: time,
        valueColor: palette.onSurface,
      ),
      _Metric(
        label: l10n.historyAvgHeart,
        value: '${average ?? '--'}',
        unit: 'BPM',
        valueColor: palette.gold,
      ),
      _Metric(
        label: l10n.historyMax,
        value: '${max ?? '--'}',
        unit: 'BPM',
        valueColor: palette.rest,
        icon: Icons.favorite,
      ),
      if (calories != null)
        _Metric(
          label: l10n.historyCalories,
          value: '$calories',
          unit: 'kcal',
          valueColor: palette.onSurface,
        ),
    ];
    if (night) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: <Widget>[for (final cell in cells) Expanded(child: cell)],
          ),
        ),
      );
    }
    return Row(
      children: <Widget>[
        for (var index = 0; index < cells.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: cells[index],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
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

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 12, color: valueColor),
              const SizedBox(width: 2),
            ],
            Flexible(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _label(palette.outline),
              ),
            ),
          ],
        ),
        Text.rich(
          TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 18,
              height: 24 / 18,
              fontWeight: FontWeight.w600,
              color: valueColor,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
            children: <InlineSpan>[
              if (unit != null)
                TextSpan(text: ' $unit', style: _label(palette.outline)),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

TextStyle _label(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: color,
  );
}

String _badge(TrainingKind kind) {
  return switch (kind) {
    TrainingKind.emom => 'EMOM',
    TrainingKind.gold => 'FC GOLD',
    TrainingKind.silver => 'FC SILVER',
    TrainingKind.bronze => 'FC BRONZE',
    TrainingKind.speedFit => 'SPEED FIT',
    TrainingKind.cardio => 'CARDIO',
    TrainingKind.strength => 'STRENGTH',
    TrainingKind.lightCardio => 'LIGHT CARDIO',
  };
}

String _when(BuildContext context, DateTime startedAt) {
  final local = startedAt.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final locale = Localizations.localeOf(context).toString();
  final clock = DateFormat.Hm(locale).format(local);
  if (day == today.subtract(const Duration(days: 1))) {
    return '${context.l10n.historyYesterday}, $clock';
  }
  if (day == today) {
    return clock;
  }
  return '${DateFormat.MMMd(locale).format(local)}, $clock';
}

String _duration(SavedTraining training) {
  final duration = training.duration;
  if (training.kind == TrainingKind.speedFit) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final tenths = duration.inMilliseconds.remainder(1000) ~/ 100;
    return '$minutes:$seconds.$tenths';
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
List<double>? _zoneShares(SavedTraining training, HeartRateZoneScale zones) {
  if (training.samples.isEmpty) {
    return null;
  }
  final counts = List<int>.filled(5, 0);
  var total = 0;
  for (final sample in training.samples) {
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
