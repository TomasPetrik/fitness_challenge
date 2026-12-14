import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync_state.dart';
import 'package:fitness_challenge/features/history/domain/cardio_style.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/pulse_level_chart.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/presentation/widgets/progression_chart.dart';
import 'package:fitness_challenge/features/progression/progression_providers.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ProgressionPage extends ConsumerStatefulWidget {
  const ProgressionPage({super.key});

  @override
  ConsumerState<ProgressionPage> createState() => _ProgressionPageState();
}

class _ProgressionPageState extends ConsumerState<ProgressionPage> {
  var _syncing = false;

  Future<void> _sync() async {
    if (_syncing) {
      return;
    }
    setState(() => _syncing = true);
    try {
      final EntryRecord record = await ref.read(entryStoreProvider).load();
      final String? email = ref
          .read(accountControllerProvider)
          .asData
          ?.value
          ?.email;
      await syncTrainingHistoryWhenAllowed(
        record: record,
        signedInEmail: email,
        api: ref.read(fitnessApiProvider),
        local: ref.read(localTrainingHistoryRepositoryProvider),
        syncState: ref.read(trainingHistorySyncStateProvider),
        preferLightPull: false,
      );
      ref.invalidate(trainingHistoryProvider);
      await ref.read(trainingHistoryProvider.future);
    } finally {
      if (mounted) {
        setState(() => _syncing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<SavedTraining>> history = ref.watch(
      trainingHistoryProvider,
    );
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: l10n.appBarProgression,
        lightTitle: l10n.appBarProgression,
        bottom: _syncing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: _progressBody(context, l10n, history),
    );
  }

  Widget _progressBody(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<SavedTraining>> history,
  ) {
    final List<SavedTraining>? cached = history.value;
    if (cached != null) {
      return _progressionList(context, l10n, cached);
    }
    return history.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stackTrace) {
        return _Message(onRefresh: _sync, message: l10n.historyLoadFailed);
      },
      data: (List<SavedTraining> trainings) =>
          _progressionList(context, l10n, trainings),
    );
  }

  Widget _progressionList(
    BuildContext context,
    AppLocalizations l10n,
    List<SavedTraining> trainings,
  ) {
    return ProgressionBody(
      progress: ref.watch(trainingProgressProvider),
      zones: ref.watch(heartRateZonesProvider),
      units: ref.watch(measurementSystemProvider),
      onRefresh: _sync,
    );
  }
}

/// Names of the finished trainings and the charts of their output.
class ProgressionBody extends StatelessWidget {
  const ProgressionBody({
    required this.progress,
    required this.units,
    this.zones,
    required this.onRefresh,
    super.key,
  });

  final TrainingProgress progress;
  final MeasurementSystem units;
  final HeartRateZoneScale? zones;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (progress.isEmpty) {
      return _Message(
        onRefresh: onRefresh,
        message: context.l10n.progressionEmpty,
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 24),
        ),
        itemCount: progress.groups.length,
        itemBuilder: (BuildContext context, int index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TrainingCard(
              group: progress.groups[index],
              units: units,
              zones: zones,
            ),
          );
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.onRefresh, required this.message});

  final Future<void> Function() onRefresh;
  final String message;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: glassContentPadding(
          context,
          const EdgeInsets.symmetric(horizontal: 32),
        ),
        children: <Widget>[
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: Center(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFonts.body,
                  fontSize: 15,
                  height: 22 / 15,
                  color: AppPalette.of(context).onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainingCard extends StatelessWidget {
  const _TrainingCard({
    required this.group,
    required this.units,
    required this.zones,
  });

  final ProgressGroup group;
  final MeasurementSystem units;
  final HeartRateZoneScale? zones;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final Color mark = protocolMarkColor(group.kind, palette);
    final CardioStyle? cardio = group.cardio;
    final bool night = palette.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: night ? palette.surface : palette.surfaceLow,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: night ? null : Border.all(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: mark.withValues(alpha: 0.14),
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                border: Border.all(color: mark.withValues(alpha: 0.45)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  cardio == null ? _badge(group.kind) : cardioBadge(cardio),
                  style: _strap(mark),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              (cardio == null ? group.kind.label : cardioName(cardio))
                  .toUpperCase(),
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: palette.onSurface,
              ),
            ),
            _StaggeredChartBlocks(
              charts: group.charts,
              mark: mark,
              units: units,
              zones: zones,
              palette: palette,
              l10n: l10n,
              brightness: palette.brightness,
            ),
          ],
        ),
      ),
    );
  }
}

/// Builds one chart block per frame so several heavy painters do not land in one jank spike.
class _StaggeredChartBlocks extends StatefulWidget {
  const _StaggeredChartBlocks({
    required this.charts,
    required this.mark,
    required this.units,
    required this.zones,
    required this.palette,
    required this.l10n,
    required this.brightness,
  });

  final List<ProgressChart> charts;
  final Color mark;
  final MeasurementSystem units;
  final HeartRateZoneScale? zones;
  final AppPalette palette;
  final AppLocalizations l10n;
  final Brightness brightness;

  @override
  State<_StaggeredChartBlocks> createState() => _StaggeredChartBlocksState();
}

class _StaggeredChartBlocksState extends State<_StaggeredChartBlocks> {
  var _visibleCharts = 1;

  @override
  void initState() {
    super.initState();
    _scheduleGrowth();
  }

  @override
  void didUpdateWidget(covariant _StaggeredChartBlocks oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.charts, widget.charts)) {
      _visibleCharts = 1;
      _scheduleGrowth();
    }
  }

  void _scheduleGrowth() {
    if (_visibleCharts >= widget.charts.length) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (_visibleCharts >= widget.charts.length) {
        return;
      }
      setState(() => _visibleCharts++);
      _scheduleGrowth();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int shown = _visibleCharts.clamp(0, widget.charts.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _chartBlocks(
        widget.charts.take(shown).toList(),
        mark: widget.mark,
        units: widget.units,
        zones: widget.zones,
        palette: widget.palette,
        l10n: widget.l10n,
        brightness: widget.brightness,
      ),
    );
  }
}

/// Volume, repetitions and pulse drop draw one line per exercise.
/// Those charts share one legend. Session measures keep their own label.
bool _perExercise(ProgressChart chart) {
  return switch (chart.measure) {
    ProgressMeasure.strengthVolume ||
    ProgressMeasure.emomVolume ||
    ProgressMeasure.repetitions ||
    ProgressMeasure.pulseDrop => chart.series.isNotEmpty,
    _ => false,
  };
}

List<Widget> _chartBlocks(
  List<ProgressChart> charts, {
  required Color mark,
  required MeasurementSystem units,
  required HeartRateZoneScale? zones,
  required AppPalette palette,
  required AppLocalizations l10n,
  required Brightness brightness,
}) {
  final List<ProgressChart> exerciseCharts = <ProgressChart>[
    for (final ProgressChart chart in charts)
      if (_perExercise(chart)) chart,
  ];
  final bool share = exerciseCharts.length > 1;
  final List<String> keys = share
      ? _exerciseKeys(exerciseCharts)
      : const <String>[];
  final Map<String, Color> colors = <String, Color>{
    for (var index = 0; index < keys.length; index++)
      keys[index]: exerciseCurveColor(index, brightness),
  };
  return <Widget>[
    for (final ProgressChart chart in charts) ...<Widget>[
      const SizedBox(height: 16),
      if (share && identical(chart, exerciseCharts.first))
        _SharedLegend(keys: keys, colors: colors, l10n: l10n),
      _ChartBlock(
        chart: chart,
        mark: mark,
        units: units,
        zones: zones,
        palette: palette,
        l10n: l10n,
        lineColors: share && _perExercise(chart) ? colors : null,
      ),
    ],
  ];
}

List<String> _exerciseKeys(List<ProgressChart> charts) {
  final List<String> keys = <String>[];
  for (final ProgressChart chart in charts) {
    for (final ProgressSeries series in chart.series) {
      if (!keys.contains(series.key)) {
        keys.add(series.key);
      }
    }
  }
  return keys;
}

bool _isExerciseKey(String key) {
  if (RegExp(r'^(?:exercise|lift)\d+$').hasMatch(key)) {
    return true;
  }
  for (final StandardMove move in StandardMove.values) {
    if (move.name == key) {
      return true;
    }
  }
  return false;
}

Color _lineColor(
  String key,
  int index,
  int count,
  Color mark,
  Brightness brightness,
) {
  if (_isExerciseKey(key)) {
    return exerciseCurveColor(index, brightness);
  }
  return progressionLineColor(mark, index, count, brightness);
}

class _SharedLegend extends StatelessWidget {
  const _SharedLegend({
    required this.keys,
    required this.colors,
    required this.l10n,
  });

  final List<String> keys;
  final Map<String, Color> colors;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final String key in keys) ...<Widget>[
            _LegendRow(color: colors[key]!, label: _seriesLabel(l10n, key)),
            const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

class _ChartBlock extends StatefulWidget {
  const _ChartBlock({
    required this.chart,
    required this.mark,
    required this.units,
    required this.zones,
    required this.palette,
    required this.l10n,
    this.lineColors,
  });

  final ProgressChart chart;
  final Color mark;
  final MeasurementSystem units;
  final HeartRateZoneScale? zones;
  final AppPalette palette;
  final AppLocalizations l10n;

  /// Exercise colors shared with the other chart. Hides this chart's own legend.
  final Map<String, Color>? lineColors;

  @override
  State<_ChartBlock> createState() => _ChartBlockState();
}

class _ChartBlockState extends State<_ChartBlock> {
  List<ProgressionLine>? _lines;
  Color Function(double bpm)? _bpmColor;
  late bool _bpm;
  late int _count;
  late bool _shared;
  late bool _several;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLines();
  }

  @override
  void didUpdateWidget(covariant _ChartBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chart != widget.chart ||
        oldWidget.units != widget.units ||
        oldWidget.zones != widget.zones ||
        oldWidget.lineColors != widget.lineColors ||
        oldWidget.mark != widget.mark ||
        oldWidget.palette != widget.palette) {
      _syncLines();
    }
  }

  void _syncLines() {
    final AppPalette palette = AppPalette.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final DateFormat dates = DateFormat.MMMd(locale);
    _count = widget.chart.series.length;
    _shared = widget.lineColors != null;
    _bpm =
        widget.chart.measure == ProgressMeasure.sessionHeart ||
        widget.chart.measure == ProgressMeasure.intervalHeart;
    final HeartRateZoneScale? scale = widget.zones;
    Color zoned(double value) => heartCurveColor(palette, scale!, value);
    _bpmColor = _bpm && scale != null ? zoned : null;
    _several = _count > 1 && !_shared;
    _lines = <ProgressionLine>[
      for (var index = 0; index < _count; index++)
        ProgressionLine(
          color: _bpm && scale != null && widget.chart.series[index].points.isNotEmpty
              ? zoned(widget.chart.series[index].points.last.value)
              : widget.lineColors?[widget.chart.series[index].key] ??
                    _lineColor(
                      widget.chart.series[index].key,
                      index,
                      _count,
                      widget.mark,
                      palette.brightness,
                    ),
          strokeWidth: _bpm ? (index == 0 ? 2.8 : 2.4) : 2.5,
          dashed: widget.chart.series[index].key == 'meanFloor',
          dots: <ProgressionDot>[
            for (final ProgressPoint point in widget.chart.series[index].points)
              ProgressionDot(
                at: point.at,
                value: _shown(point.value),
                valueLabel: _label(_shown(point.value)),
                dateLabel: dates.format(point.at.toLocal()),
                color: _bpm && scale != null ? zoned(_shown(point.value)) : null,
              ),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final List<ProgressionLine> lines = _lines!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (_several || _shared)
          Text(
            _hint(widget.l10n, widget.chart.measure, widget.units).toUpperCase(),
            style: _strap(palette.onSurfaceVariant),
          )
        else
          _LegendRow(
            color: lines.first.color,
            label: _hint(widget.l10n, widget.chart.measure, widget.units),
            value: _span(widget.chart.series.first),
          ),
        if (_several) ...<Widget>[
          const SizedBox(height: 8),
          for (var index = 0; index < _count; index++) ...<Widget>[
            _LegendRow(
              color: lines[index].color,
              label: _seriesLabel(widget.l10n, widget.chart.series[index].key),
              value: _span(widget.chart.series[index]),
            ),
            const SizedBox(height: 4),
          ],
        ],
        SizedBox(height: _shared ? 8 : 4),
        ProgressionChart(
          lines: lines,
          dateColor: palette.onSurfaceVariant,
          band: _bpm,
          bpmAxis: _bpm,
          bpmColor: _bpmColor,
        ),
      ],
    );
  }

  double _shown(double stored) {
    if (widget.chart.measure != ProgressMeasure.strengthVolume ||
        widget.units == MeasurementSystem.metric) {
      return stored;
    }
    return stored * BodyWeight.poundsPerKilogram;
  }

  String _label(double value) {
    return switch (widget.chart.measure) {
      ProgressMeasure.finishSeconds => _clock(
        Duration(milliseconds: (value * 1000).round()),
        tenths: true,
      ),
      ProgressMeasure.workMinutes => _clock(
        Duration(seconds: (value * 60).round()),
      ),
      ProgressMeasure.pulseDrop ||
      ProgressMeasure.intervalHeart ||
      ProgressMeasure.sessionHeart => value.round().toString(),
      ProgressMeasure.intervalLoad ||
      ProgressMeasure.sessionTiming => _clock(
        Duration(seconds: value.round()),
      ),
      _ => _number(value),
    };
  }

  String _span(ProgressSeries series) {
    if (series.points.isEmpty) {
      return '';
    }
    final String first = _label(_shown(series.points.first.value));
    if (series.points.length == 1) {
      return first;
    }
    final String last = _label(_shown(series.points.last.value));
    return '$first → $last';
  }
}

String _seriesLabel(AppLocalizations l10n, String key) {
  for (final StandardMove move in StandardMove.values) {
    if (move.name == key) {
      return standardMoveTitle(l10n, move);
    }
  }
  if (key == 'duration') {
    return l10n.progressionTime;
  }
  if (key == 'workClock') {
    return l10n.progressionWork;
  }
  if (key == 'restClock') {
    return l10n.progressionRest;
  }
  if (key == 'meanPeak') {
    return l10n.progressionMeanPeak;
  }
  if (key == 'meanDrop') {
    return l10n.progressionMeanDrop;
  }
  if (key == 'meanFloor') {
    return l10n.progressionAfterMinute;
  }
  if (key == 'meanTrough') {
    return l10n.progressionMeanFloor;
  }
  if (key == 'meanAfterRest') {
    return l10n.progressionAfterRest;
  }
  if (key == 'meanBeforeMinute') {
    return l10n.progressionBeforeMinute;
  }
  final RegExpMatch? exercise = RegExp(
    r'^(?:exercise|lift)(\d+)$',
  ).firstMatch(key);
  if (exercise != null) {
    return l10n.exerciseNumber(int.parse(exercise.group(1)!) + 1);
  }
  return key;
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.label, this.value = ''});

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Row(
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 8),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.body,
              fontSize: 13,
              height: 18 / 13,
              color: palette.onSurface,
            ),
          ),
        ),
        if (value.isNotEmpty) ...<Widget>[
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 16,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ],
    );
  }
}

/// Zone colors from the heart-rate chart. Zone 5 uses the chart line's red.
Color heartCurveColor(
  AppPalette palette,
  HeartRateZoneScale zones,
  double bpm,
) {
  final List<Color> colors = <Color>[
    palette.zone(1),
    palette.zone(2),
    palette.zone(3),
    palette.zone(4),
    palette.rest,
  ];
  final List<HeartRateZone> steps = zones.zones;
  if (bpm <= steps.first.lowerBpm) {
    return colors.first;
  }
  if (bpm >= steps.last.upperBpm) {
    return colors.last;
  }
  for (var index = 0; index < steps.length; index++) {
    final HeartRateZone zone = steps[index];
    final double start = zone.lowerBpm.toDouble();
    final double end = zone.upperBpm.toDouble();
    if (bpm > end && index < steps.length - 1) {
      continue;
    }
    final double span = end - start;
    final double t = span <= 0 ? 1.0 : ((bpm - start) / span).clamp(0.0, 1.0);
    final Color here = colors[index];
    final Color previous = index == 0 ? here : colors[index - 1];
    final Color next = index == colors.length - 1 ? here : colors[index + 1];
    if (t < 0.5) {
      return Color.lerp(previous, here, t + 0.5)!;
    }
    return Color.lerp(here, next, t - 0.5)!;
  }
  return colors.last;
}

String _hint(
  AppLocalizations l10n,
  ProgressMeasure measure,
  MeasurementSystem units,
) {
  return switch (measure) {
    ProgressMeasure.strengthVolume => l10n.progressionStrengthHint(
      BodyWeight.unit(units),
    ),
    ProgressMeasure.emomVolume => l10n.progressionVolumeEmom,
    ProgressMeasure.workMinutes => l10n.progressionWork,
    ProgressMeasure.exerciseCount => l10n.progressionExercises,
    ProgressMeasure.repetitions => l10n.progressionRepetitions,
    ProgressMeasure.finishSeconds => l10n.progressionTime,
    ProgressMeasure.averageHeart => l10n.progressionAverageHeart,
    ProgressMeasure.pulseDrop => l10n.progressionPulseDrop,
    ProgressMeasure.intervalHeart ||
    ProgressMeasure.sessionHeart => l10n.progressionHeart,
    ProgressMeasure.intervalLoad => l10n.progressionInterval,
    ProgressMeasure.sessionTiming => l10n.progressionSessionTiming,
  };
}

String _number(double value) {
  if ((value - value.roundToDouble()).abs() < 0.05) {
    return value.round().toString();
  }
  return value.toStringAsFixed(1);
}

String _clock(Duration duration, {bool tenths = false}) {
  final String minutes = duration.inMinutes
      .remainder(60)
      .toString()
      .padLeft(2, '0');
  final String seconds = duration.inSeconds
      .remainder(60)
      .toString()
      .padLeft(2, '0');
  final String body = duration.inHours > 0
      ? '${duration.inHours}:$minutes:$seconds'
      : '$minutes:$seconds';
  if (!tenths) {
    return body;
  }
  final int tenth = duration.inMilliseconds.remainder(1000) ~/ 100;
  return '$body.$tenth';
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

TextStyle _strap(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: color,
  );
}
