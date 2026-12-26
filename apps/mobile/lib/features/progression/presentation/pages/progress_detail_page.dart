import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/app/widgets/chart_section.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/presentation/progress_text.dart';
import 'package:fitness_challenge/features/progression/presentation/widgets/progress_verdict.dart';
import 'package:fitness_challenge/features/progression/presentation/widgets/progression_chart.dart';
import 'package:fitness_challenge/features/progression/progression_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The large chart of one line, with its neighbors one tap away.
class ProgressDetailPage extends ConsumerWidget {
  const ProgressDetailPage({required this.opened, super.key});

  final ProgressMetric opened;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final MeasurementSystem units = ref.watch(measurementSystemProvider);
    final ProgressText text = ProgressText(context, units);
    final bool isRecovery = opened.topic == ProgressTopic.recovery;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(
        darkTitle: isRecovery
            ? l10n.progressGroupRecovery
            : text.trainingName(opened.kind, opened.cardio),
        showCrest: false,
        showProfile: false,
      ),
      body: ProgressDetailBody(
        metrics: progressNeighbors(ref.watch(trainingProgressProvider), opened),
        opened: opened,
        units: units,
      ),
    );
  }
}

/// Lifts of the same training, or recovery after every type of training.
List<ProgressMetric> progressNeighbors(
  TrainingProgress progress,
  ProgressMetric opened,
) {
  if (opened.topic == ProgressTopic.recovery) {
    return <ProgressMetric>[
      for (final ProgressSection section in progress.sections)
        ?section.recovery,
    ];
  }
  return <ProgressMetric>[
    for (final ProgressSection section in progress.sections)
      if (section.kind == opened.kind) ...section.metrics,
  ];
}

class ProgressDetailBody extends StatefulWidget {
  const ProgressDetailBody({
    required this.metrics,
    required this.opened,
    required this.units,
    super.key,
  });

  final List<ProgressMetric> metrics;
  final ProgressMetric opened;
  final MeasurementSystem units;

  @override
  State<ProgressDetailBody> createState() => _ProgressDetailBodyState();
}

class _ProgressDetailBodyState extends State<ProgressDetailBody> {
  late ProgressMetric _chosen = widget.opened;

  static bool _isSame(ProgressMetric a, ProgressMetric b) =>
      a.kind == b.kind && a.cardio == b.cardio && a.key == b.key;

  String _optionName(ProgressText text, ProgressMetric metric) {
    return switch (metric.topic) {
      ProgressTopic.speedFitTime => text.repetitions(metric),
      ProgressTopic.recovery => text.trainingName(metric.kind, metric.cardio),
      _ => text.name(metric),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ProgressText text = ProgressText(context, widget.units);
    // A sync may have replaced the lines since the page was opened.
    final ProgressMetric? metric = widget.metrics
        .where((ProgressMetric metric) => _isSame(metric, _chosen))
        .firstOrNull;
    if (metric == null) {
      return const SizedBox.shrink();
    }
    final Color mark = protocolMarkColor(metric.kind, palette);
    return ListView(
      padding: glassContentPadding(
        context,
        const EdgeInsets.only(top: 8, bottom: 24),
      ),
      children: <Widget>[
        if (widget.metrics.length > 1)
          _Options(
            names: <String>[
              for (final ProgressMetric option in widget.metrics)
                _optionName(text, option),
            ],
            selected: widget.metrics.indexOf(metric),
            onSelect: (int index) =>
                setState(() => _chosen = widget.metrics[index]),
          ),
        _Headline(metric: metric, text: text),
        _chart(context, <ProgressMetric>[metric], <Color>[mark], text),
        if (metric.topic == ProgressTopic.recovery)
          _pulses(context, metric, text)
        else
          for (final ProgressMetric more in metric.more)
            _chart(context, <ProgressMetric>[more], <Color>[mark], text),
        _Trainings(metric: metric, text: text),
      ],
    );
  }

  Widget _chart(
    BuildContext context,
    List<ProgressMetric> lines,
    List<Color> colors,
    ProgressText text, {
    List<ChartLegendEntry> legend = const <ChartLegendEntry>[],
  }) {
    final ProgressMetric metric = lines.first;
    final AppLocalizations l10n = context.l10n;
    return ChartSection(
      // A new line starts without the point selected on the last one.
      key: ValueKey<String>('${metric.topic.name} ${metric.key}'),
      title: text.title(metric),
      hint: text.explanation(metric),
      plotGap: 20,
      legend: <ChartLegendEntry>[
        ...legend,
        if (metric.testedMax != null) ...<ChartLegendEntry>[
          ChartLegendEntry(color: colors.first, label: l10n.progressActual),
          ChartLegendEntry(
            color: testedMaxColor(AppPalette.of(context)),
            label: l10n.progressTestedMax,
          ),
        ],
      ],
      plot: (BuildContext context, {required bool expanded}) =>
          ProgressionChart(
            lines: lines,
            colors: colors,
            text: text,
            expanded: expanded,
          ),
    );
  }

  /// The peak and the recovered pulse share one scale. The gap between them
  /// is the drop.
  Widget _pulses(
    BuildContext context,
    ProgressMetric metric,
    ProgressText text,
  ) {
    if (metric.more.length < 2) {
      return const SizedBox.shrink();
    }
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final List<Color> colors = <Color>[palette.rest, palette.zone(1)];
    return _chart(
      context,
      metric.more,
      colors,
      text,
      legend: <ChartLegendEntry>[
        ChartLegendEntry(color: colors.first, label: l10n.progressionMeanPeak),
        ChartLegendEntry(
          color: colors.last,
          label: metric.kind == TrainingKind.emom
              ? l10n.progressionBeforeMinute
              : l10n.progressionAfterMinute,
        ),
      ],
    );
  }
}

/// Names of the neighbors in one row that scrolls sideways.
class _Options extends StatelessWidget {
  const _Options({
    required this.names,
    required this.selected,
    required this.onSelect,
  });

  final List<String> names;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 20,
        children: <Widget>[
          for (final (int index, String name) in names.indexed)
            Semantics(
              button: true,
              selected: index == selected,
              child: InkWell(
                onTap: () => onSelect(index),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: index == selected
                            ? palette.amber
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    name,
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w600,
                      color: index == selected
                          ? palette.onSurface
                          : palette.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The last training in large figures.
class _Headline extends StatelessWidget {
  const _Headline({required this.metric, required this.text});

  final ProgressMetric metric;
  final ProgressText text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ProgressPoint last = metric.last;
    final String? change = text.change(metric);
    final TextStyle small = TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 13,
      height: 18 / 13,
      color: palette.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(text.date(last.at), style: small),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 10,
            children: <Widget>[
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text.full(metric, last.value),
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 36,
                      height: 44 / 36,
                      fontWeight: FontWeight.w600,
                      color: palette.onSurface,
                    ),
                  ),
                ),
              ),
              if (change != null)
                Text(change, textDirection: TextDirection.ltr, style: small),
            ],
          ),
          if (last.verdict case final ProgressVerdict verdict)
            Row(
              spacing: 12,
              children: <Widget>[
                ProgressVerdictLabel(verdict: verdict, size: 13),
                Flexible(
                  child: Text(
                    '${text.l10n.progressPlanRange}: '
                    '${text.range(metric.topic, last.target!)}',
                    style: small,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Every training of the line, the last one first.
class _Trainings extends StatelessWidget {
  const _Trainings({required this.metric, required this.text});

  final ProgressMetric metric;
  final ProgressText text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TextStyle small = TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 13,
      height: 18 / 13,
      color: palette.onSurfaceVariant,
    );
    return TitledSection(
      title: text.l10n.progressTrainings,
      gap: 4,
      child: Column(
        children: <Widget>[
          for (final ProgressPoint point in metric.points.reversed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                spacing: 12,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          text.date(point.at),
                          style: small.copyWith(
                            fontSize: 14,
                            color: palette.onSurface,
                          ),
                        ),
                        if (text.sets(point) case final String sets)
                          Text(
                            sets,
                            textDirection: TextDirection.ltr,
                            style: small,
                          ),
                      ],
                    ),
                  ),
                  if (point.verdict case final ProgressVerdict verdict)
                    ProgressVerdictLabel(verdict: verdict),
                  // The verdicts stay in one column under each other.
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 68),
                    child: Text(
                      text.full(metric, point.value),
                      textAlign: TextAlign.end,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 18,
                        height: 22 / 18,
                        fontWeight: FontWeight.w600,
                        color: palette.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
