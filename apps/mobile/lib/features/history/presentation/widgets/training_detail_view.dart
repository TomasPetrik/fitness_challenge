import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/emom_reps.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/emom_output_chart.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/performance_chart.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/speed_fit_attempt_pager.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/energy_expenditure.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Finished-training detail. The name sits in the app bar.
/// The work block follows the kind: a named standard, recorded reps, or lifts.
class TrainingDetailView extends ConsumerWidget {
  const TrainingDetailView({
    required this.training,
    this.attempts = const <SavedTraining>[],
    this.onAttempt,
    this.footer,
    super.key,
  });

  final SavedTraining training;

  /// Speed Fit attempts of the same day, oldest first, with [training] among
  /// them. More than one makes the heart-rate chart turn between them.
  final List<SavedTraining> attempts;

  /// The chart turned to this attempt. The caller passes it as [training].
  final ValueChanged<SavedTraining>? onAttempt;

  /// Extra block under the shared summary, such as the rep entry form.
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final zones = ref.watch(heartRateZonesProvider);
    final athlete = switch (ref.watch(athleteProfileProvider)) {
      AthleteProfileReady(:final profile) => profile,
      _ => null,
    };
    final calories = caloriesForAthlete(
      athlete,
      kind: training.kind,
      samples: training.samples,
      startedAt: training.startedAt,
      endedAt: training.endedAt,
    );
    final shares = _zoneShares(training, zones);
    final bool namesNeedPlan =
        training.kind == TrainingKind.emom && !training.hasExerciseMoves;
    final needsPlan =
        training.kind == TrainingKind.emom &&
        training.hasExerciseReps &&
        !training.hasEmomCounts;
    final plan = namesNeedPlan || needsPlan
        ? ref.watch(lastEmomPlanProvider).asData?.value
        : null;
    final output = emomOutputBars(training, l10n, plan: plan);
    final bool strengthNeedsPlan =
        training.kind == TrainingKind.strength &&
        !training.hasExerciseMoves &&
        (training.hasExerciseWeights || training.hasExerciseSetReps);
    final strengthPlan = strengthNeedsPlan
        ? ref.watch(lastStrengthPlanProvider).asData?.value
        : null;
    final strengthOutput = strengthVolumeBars(
      training,
      l10n,
      plan: strengthPlan,
    );
    final SavedTraining? previous = previousSameCardio(
      ref.watch(trainingHistoryProvider).asData?.value ??
          const <SavedTraining>[],
      training,
    );
    final int attempt = attempts.length < 2
        ? -1
        : attempts.indexWhere((SavedTraining other) => other.id == training.id);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: glassContentPadding(
        context,
        const EdgeInsets.only(top: 8, bottom: 24),
      ),
      // The charts bring their own margins, below a line across the screen.
      children: <Widget>[
        _Margins(
          child: _MetricGrid(training: training, calories: calories),
        ),
        PerformanceCharts(training: training),
        if (output.isNotEmpty)
          EmomOutputChart(training: training, bars: output, plan: plan),
        if (strengthOutput.isNotEmpty)
          StrengthVolumeChart(
            training: training,
            bars: strengthOutput,
            plan: strengthPlan,
          ),
        if (attempt >= 0)
          SpeedFitAttemptPager(
            // Another set of attempts starts on the page of [training].
            key: ValueKey<String>(
              attempts.map((SavedTraining other) => other.id).join(','),
            ),
            attempts: attempts,
            selected: attempt,
            zones: zones,
            onSelected: (SavedTraining other) => onAttempt?.call(other),
          )
        else if (training.samples.isNotEmpty)
          HeartRateChart(
            samples: training.samples,
            zones: zones,
            startedAt: training.startedAt,
            endedAt: training.endedAt,
            previous: previous?.samples ?? const [],
            previousStartedAt: previous?.startedAt,
            previousEndedAt: previous?.endedAt,
          ),
        if (shares != null) ...<Widget>[
          const SizedBox(height: 12),
          _Margins(
            child: _ZoneCard(training: training, shares: shares),
          ),
        ],
        if (_workRows(
              context,
              training,
              emomPlan: plan,
              strengthPlan: strengthPlan,
            )
            case final List<_WorkRow> rows when rows.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          _Margins(
            child: _WorkCard(kind: training.kind, rows: rows),
          ),
        ],
        if (footer != null) ...<Widget>[
          const SizedBox(height: 12),
          _Margins(child: footer!),
        ],
      ],
    );
  }
}

class _Margins extends StatelessWidget {
  const _Margins({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: child,
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.training, required this.calories});

  final SavedTraining training;
  final int? calories;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final bpm = l10n.bpm;
    final tiles = <Widget>[
      _Tile(
        label: l10n.historyAvgHeart,
        value: '${training.averageBpm ?? '--'}',
        unit: bpm,
      ),
      _Tile(
        label: l10n.historyCalories,
        value: calories == null ? '--' : '$calories',
        unit: calories == null ? null : 'kcal',
      ),
      _Tile(
        label: l10n.detailMaxHeart,
        value: '${training.maxBpm ?? '--'}',
        unit: bpm,
        valueColor: palette.rest,
      ),
    ];
    return Row(
      children: <Widget>[
        for (var index = 0; index < tiles.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: 8),
          Expanded(child: tiles[index]),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    this.unit,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? unit;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final night = palette.brightness == Brightness.dark;
    return SizedBox(
      height: 104,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: night ? palette.canvas : palette.surface,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          border: night ? null : Border.all(color: palette.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _label(palette.outline, 12),
              ),
              const Spacer(),
              // Four digits on a narrow phone shrink instead of being cut.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    text: value,
                    style: _headline(valueColor ?? palette.onSurface, 36),
                    children: <InlineSpan>[
                      if (unit != null)
                        TextSpan(
                          text: ' $unit',
                          style: _label(palette.outline, 12),
                        ),
                    ],
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoneCard extends StatelessWidget {
  const _ZoneCard({required this.training, required this.shares});

  final SavedTraining training;
  final List<double> shares;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    var peak = 0.0;
    for (final share in shares) {
      if (share > peak) {
        peak = share;
      }
    }
    return _Section(
      title: l10n.detailZones,
      child: Column(
        children: <Widget>[
          for (var number = 5; number >= 1; number--)
            Padding(
              padding: EdgeInsets.only(bottom: number == 1 ? 0 : 10),
              child: _ZoneLine(
                number: number,
                color: palette.zone(number),
                fraction: peak <= 0
                    ? 0
                    : (shares[number - 1] / peak).clamp(0.0, 1.0),
                time: _clock(
                  Duration(
                    microseconds: shares[number - 1] <= 0
                        ? 0
                        : (training.duration.inMicroseconds *
                                  shares[number - 1])
                              .round(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ZoneLine extends StatelessWidget {
  const _ZoneLine({
    required this.number,
    required this.color,
    required this.fraction,
    required this.time,
  });

  final int number;
  final Color color;
  final double fraction;
  final String time;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ink = color.computeLuminance() > 0.45
        ? const Color(0xFF0F172A)
        : const Color(0xFFFFFFFF);
    return Row(
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Center(child: Text('$number', style: _headline(ink, 14))),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final width = constraints.maxWidth * fraction;
              return SizedBox(
                height: 14,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.surfaceHigh,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    if (width > 0)
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: width,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(4),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          child: Text(
            time,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontFamily: AppFonts.body,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              color: palette.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _WorkCard extends StatelessWidget {
  const _WorkCard({required this.kind, required this.rows});

  final TrainingKind kind;
  final List<_WorkRow> rows;

  @override
  Widget build(BuildContext context) {
    final mark = protocolMarkColor(kind, AppPalette.of(context));
    return _Section(
      title: context.l10n.detailReps,
      child: kind == TrainingKind.emom
          ? Column(
              children: <Widget>[
                for (var index = 0; index < rows.length; index++) ...<Widget>[
                  if (index > 0)
                    Divider(
                      height: 1,
                      color: AppPalette.of(
                        context,
                      ).outline.withValues(alpha: 0.35),
                    ),
                  _EmomRepRow(mark: mark, row: rows[index]),
                ],
              ],
            )
          : Column(
              children: <Widget>[
                for (var index = 0; index < rows.length; index++) ...<Widget>[
                  if (index > 0) const SizedBox(height: 8),
                  _WorkTile(mark: mark, index: index + 1, row: rows[index]),
                ],
              ],
            ),
    );
  }
}

class _EmomRepRow extends StatelessWidget {
  const _EmomRepRow({required this.mark, required this.row});

  final Color mark;
  final _WorkRow row;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final bool night = palette.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  row.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _headline(palette.onSurface, 14),
                ),
              ),
              const SizedBox(width: 12),
              Text(row.total, style: _headline(mark, 16)),
            ],
          ),
          if (row.marks.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final String markValue in row.marks)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: night ? palette.surfaceHigh : palette.canvas,
                      borderRadius: const BorderRadius.all(Radius.circular(4)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(markValue, style: _label(palette.onSurface)),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WorkTile extends StatelessWidget {
  const _WorkTile({required this.mark, required this.index, required this.row});

  final Color mark;
  final int index;
  final _WorkRow row;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final night = palette.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: night ? palette.surfaceLow : palette.surface,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: mark.withValues(alpha: 0.18),
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    child: Text('$index', style: _headline(mark, 16)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    row.title.toUpperCase(),
                    style: _headline(palette.onSurface, 16),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(row.total, style: _headline(mark, 18)),
                    Text(
                      context.l10n.detailTotal.toUpperCase(),
                      style: _label(palette.outline),
                    ),
                  ],
                ),
              ],
            ),
            if (row.marks.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final markValue in row.marks)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: night ? palette.surfaceHigh : palette.canvas,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(4),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          markValue,
                          style: _label(palette.onSurface),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WorkRow {
  const _WorkRow({
    required this.title,
    required this.total,
    this.marks = const <String>[],
  });

  final String title;
  final String total;
  final List<String> marks;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title.toUpperCase(), style: _headline(palette.onSurface, 16)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final bool night = palette.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: night ? palette.surface : palette.surfaceLow,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: night ? null : Border.all(color: palette.outlineVariant),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

List<_WorkRow> _workRows(
  BuildContext context,
  SavedTraining training, {
  EmomPlan? emomPlan,
  StrengthPlan? strengthPlan,
}) {
  final l10n = context.l10n;
  if (training.kind == TrainingKind.strength &&
      (training.hasExerciseWeights || training.hasExerciseSetReps)) {
    final count =
        training.exerciseSetReps.length > training.exerciseWeights.length
        ? training.exerciseSetReps.length
        : training.exerciseWeights.length;
    return <_WorkRow>[
      for (var index = 0; index < count; index++)
        if (_strengthVisible(training, index))
          _WorkRow(
            title: trainingExerciseTitle(
              l10n,
              training,
              index,
              strengthPlan: strengthPlan,
            ),
            total:
                index < training.exerciseWeights.length &&
                    training.exerciseWeights[index].trim().isNotEmpty
                ? training.exerciseWeights[index].trim()
                : '--',
            marks: index < training.exerciseSetReps.length
                ? <String>[
                    for (final reps in training.exerciseSetReps[index])
                      if (reps != null) '$reps',
                  ]
                : const <String>[],
          ),
    ];
  }
  if (training.kind == TrainingKind.emom && emomHasMinuteReps(training)) {
    return <_WorkRow>[
      for (var index = 0; index < training.exerciseSetReps.length; index++)
        if (emomExerciseVolume(training, index) case final int volume)
          _WorkRow(
            title: trainingExerciseTitle(
              l10n,
              training,
              index,
              emomPlan: emomPlan,
            ),
            total: '$volume',
            marks: <String>[
              for (final int? reps in training.exerciseSetReps[index])
                if (reps != null) '$reps',
            ],
          ),
    ];
  }
  if (!training.hasExerciseReps || training.kind == TrainingKind.cardio) {
    return const <_WorkRow>[];
  }
  return <_WorkRow>[
    for (var index = 0; index < training.exerciseReps.length; index++)
      if (training.exerciseReps[index] != null)
        _WorkRow(
          title: trainingExerciseTitle(
            l10n,
            training,
            index,
            emomPlan: emomPlan,
          ),
          total: '${training.exerciseReps[index]}',
        ),
  ];
}

bool _strengthVisible(SavedTraining training, int index) {
  final weight = index < training.exerciseWeights.length
      ? training.exerciseWeights[index].trim()
      : '';
  final sets = index < training.exerciseSetReps.length
      ? training.exerciseSetReps[index]
      : const <int?>[];
  return weight.isNotEmpty || sets.any((int? reps) => reps != null);
}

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

String _clock(Duration duration) {
  final hours = duration.inHours.toString().padLeft(2, '0');
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

TextStyle _headline(Color color, double size) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: color,
  );
}

TextStyle _label(Color color, [double size = 10]) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: size,
    height: 1.4,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: color,
  );
}
