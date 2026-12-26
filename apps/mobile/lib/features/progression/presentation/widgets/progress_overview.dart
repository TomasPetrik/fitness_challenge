import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/data/progress_layout_store.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/domain/weekly_advice.dart';
import 'package:fitness_challenge/features/progression/presentation/progress_text.dart';
import 'package:fitness_challenge/features/progression/presentation/widgets/progress_spark.dart';
import 'package:fitness_challenge/features/progression/presentation/widgets/progress_verdict.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Lines under one title.
class ProgressGroup {
  const ProgressGroup({required this.title, required this.metrics, this.hint});

  final String title;
  final String? hint;
  final List<ProgressMetric> metrics;

  /// The list puts one question into each group, and recovery has its own.
  /// The grid keeps every training type together with its recovery.
  static List<ProgressGroup> of(
    TrainingProgress progress,
    ProgressLayout layout,
    ProgressText text,
  ) {
    final AppLocalizations l10n = text.l10n;
    final List<ProgressGroup> groups = switch (layout) {
      ProgressLayout.list => <ProgressGroup>[
        ProgressGroup(
          title: l10n.programPartStrength,
          hint: l10n.progressStrengthHint,
          metrics: _leads(progress, <TrainingKind>[TrainingKind.strength]),
        ),
        ProgressGroup(
          title: TrainingKind.emom.label,
          hint: l10n.progressEmomHint,
          metrics: _leads(progress, <TrainingKind>[TrainingKind.emom]),
        ),
        ProgressGroup(
          title: l10n.progressGroupSimulation,
          metrics: _leads(progress, <TrainingKind>[
            TrainingKind.gold,
            TrainingKind.silver,
            TrainingKind.bronze,
            TrainingKind.speedFit,
          ]),
        ),
        ProgressGroup(
          title: l10n.progressGroupRecovery,
          hint: l10n.progressRecoveryHint,
          metrics: <ProgressMetric>[
            for (final ProgressSection section in progress.sections)
              ?section.recovery,
          ],
        ),
      ],
      ProgressLayout.grid => <ProgressGroup>[
        for (final ProgressSection section in progress.sections)
          ProgressGroup(
            title: text.trainingName(section.kind, section.cardio),
            metrics: <ProgressMetric>[
              for (final ProgressMetric metric in section.metrics)
                if (metric.isLead) metric,
              ?section.recovery,
            ],
          ),
      ],
    };
    return <ProgressGroup>[
      for (final ProgressGroup group in groups)
        if (group.metrics.isNotEmpty) group,
    ];
  }

  static List<ProgressMetric> _leads(
    TrainingProgress progress,
    List<TrainingKind> kinds,
  ) {
    return <ProgressMetric>[
      for (final ProgressSection section in progress.sections)
        if (kinds.contains(section.kind))
          for (final ProgressMetric metric in section.metrics)
            if (metric.isLead) metric,
    ];
  }
}

/// Week of the program and how much of it is on plan.
class ProgressSummary extends StatelessWidget {
  const ProgressSummary({
    required this.progress,
    required this.text,
    super.key,
  });

  final TrainingProgress progress;
  final ProgressText text;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final int? week = progress.week;
    final int? count = progress.weekCount;
    final ({int keeping, int compared}) plan = progress.plan;
    if (week == null || count == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: <Widget>[
          Text(
            l10n.progressWeek(week, count),
            style: _display(palette, size: 24),
          ),
          if (plan.compared > 0)
            Text(
              l10n.progressPlanSummary(plan.keeping, plan.compared),
              style: _body(palette, size: 14),
            ),
          ..._advice(l10n, palette),
        ],
      ),
    );
  }

  /// The decision of chapter 9.7.1 in one short line for each case.
  List<Widget> _advice(AppLocalizations l10n, AppPalette palette) {
    final WeeklyAdvice advice = WeeklyAdvice.of(progress);
    if (advice.isEmpty) {
      return const <Widget>[];
    }
    final bool isCalm = advice.hold.isEmpty && advice.reduce.isEmpty;
    final List<String> lines = <String>[
      if (advice.reduce.isNotEmpty)
        l10n.progressAdviceReduce(
          <String>[
            for (final ProgressMetric metric in advice.reduce)
              text.advised(metric, isReduced: true),
          ].join(', '),
        ),
      if (advice.hold.isNotEmpty)
        l10n.progressAdviceHold(
          <String>[
            for (final ProgressMetric metric in advice.hold)
              text.advised(metric),
          ].join(', '),
        ),
      if (isCalm)
        l10n.progressAdviceGoOn
      else if (advice.goOn.isNotEmpty)
        l10n.progressAdviceOthers,
    ];
    return <Widget>[
      const SizedBox(height: 8),
      Text(l10n.progressAdviceTitle, style: _display(palette, size: 16)),
      for (final String line in lines)
        Text(
          line,
          style: _body(palette, size: 14).copyWith(color: palette.onSurface),
        ),
    ];
  }
}

/// One group in the chosen look, under a line across the screen.
class ProgressGroupView extends StatelessWidget {
  const ProgressGroupView({
    required this.group,
    required this.layout,
    required this.text,
    required this.onOpen,
    super.key,
  });

  final ProgressGroup group;
  final ProgressLayout layout;
  final ProgressText text;
  final void Function(ProgressMetric metric) onOpen;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Semantics(
                header: true,
                child: Text(
                  group.title.toUpperCase(),
                  style: _display(palette, size: 20),
                ),
              ),
            ),
            if (group.hint case final String hint)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(hint, style: _body(palette, size: 13)),
              ),
            const SizedBox(height: 4),
            ...switch (layout) {
              ProgressLayout.list => <Widget>[
                for (final ProgressMetric metric in group.metrics)
                  _MetricRow(
                    metric: metric,
                    text: text,
                    onOpen: () => onOpen(metric),
                  ),
              ],
              ProgressLayout.grid => _tiles(),
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _tiles() {
    Widget tile(int index) => Expanded(
      child: index < group.metrics.length
          ? _MetricTile(
              metric: group.metrics[index],
              text: text,
              onOpen: () => onOpen(group.metrics[index]),
            )
          : const SizedBox.shrink(),
    );
    return <Widget>[
      for (var index = 0; index < group.metrics.length; index += 2)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: <Widget>[tile(index), tile(index + 1)],
          ),
        ),
    ];
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.metric,
    required this.text,
    required this.onOpen,
  });

  final ProgressMetric metric;
  final ProgressText text;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final String? change = text.change(metric);
    return InkWell(
      onTap: onOpen,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            spacing: 12,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      text.name(metric),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _body(
                        palette,
                        size: 14,
                      ).copyWith(color: palette.onSurface),
                    ),
                    ?_metricNote(metric, text, palette),
                  ],
                ),
              ),
              SizedBox(
                width: 84,
                height: 40,
                child: ProgressSpark(
                  metric: metric,
                  color: protocolMarkColor(metric.kind, palette),
                ),
              ),
              // One width for all, so the small lines stay under each other.
              SizedBox(
                width: 92,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        text.full(metric, metric.last.value),
                        textDirection: TextDirection.ltr,
                        style: _display(palette, size: 18),
                      ),
                    ),
                    if (change != null)
                      Text(
                        change,
                        textDirection: TextDirection.ltr,
                        style: _body(palette, size: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.metric,
    required this.text,
    required this.onOpen,
  });

  final ProgressMetric metric;
  final ProgressText text;
  final VoidCallback onOpen;

  /// The group already names the training, so a tile of the whole training
  /// says what it measures.
  String get _title => metric.topic == ProgressTopic.recovery || metric.key.isEmpty
      ? text.title(metric)
      : metric.topic == ProgressTopic.speedFitTime
      ? text.repetitions(metric)
      : text.name(metric);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final String? change = text.change(metric);
    return InkWell(
      onTap: onOpen,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              _title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _body(palette, size: 13),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 6,
              children: <Widget>[
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text.full(metric, metric.last.value),
                      textDirection: TextDirection.ltr,
                      style: _display(palette, size: 22),
                    ),
                  ),
                ),
                if (change != null)
                  Text(
                    change,
                    textDirection: TextDirection.ltr,
                    style: _body(palette, size: 12),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 72,
              width: double.infinity,
              child: ProgressSpark(
                metric: metric,
                color: protocolMarkColor(metric.kind, palette),
              ),
            ),
            if (metric.verdict case final ProgressVerdict verdict)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: ProgressVerdictLabel(verdict: verdict),
              ),
          ],
        ),
      ),
    );
  }
}

/// Verdict of an exercise, or what a measure of the training counts.
Widget? _metricNote(
  ProgressMetric metric,
  ProgressText text,
  AppPalette palette,
) {
  if (metric.verdict case final ProgressVerdict verdict) {
    return ProgressVerdictLabel(verdict: verdict);
  }
  final String? note = switch (metric.topic) {
    ProgressTopic.speedFitTime => text.repetitions(metric),
    ProgressTopic.stationPace ||
    ProgressTopic.stationTotal ||
    ProgressTopic.sessionLength ||
    ProgressTopic.strengthVolume => text.title(metric),
    ProgressTopic.recovery when metric.kind == TrainingKind.emom =>
      text.l10n.progressionBeforeMinute,
    _ => null,
  };
  return note == null ? null : Text(note, style: _body(palette, size: 12));
}

TextStyle _display(AppPalette palette, {required double size}) => TextStyle(
  fontFamily: AppFonts.display,
  fontSize: size,
  height: 1.3,
  fontWeight: FontWeight.w600,
  letterSpacing: 0.3,
  color: palette.onSurface,
);

TextStyle _body(AppPalette palette, {required double size}) => TextStyle(
  fontFamily: AppFonts.body,
  fontSize: size,
  height: 1.4,
  color: palette.onSurfaceVariant,
);
