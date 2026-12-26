import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/chart_section.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Heart-rate charts of the Speed Fit attempts, one on each page. The title
/// names the shown attempt and its time.
class SpeedFitAttemptPager extends StatefulWidget {
  const SpeedFitAttemptPager({
    required this.attempts,
    required this.selected,
    required this.zones,
    required this.onSelected,
    super.key,
  });

  /// Oldest first.
  final List<SavedTraining> attempts;
  final int selected;
  final HeartRateZoneScale zones;
  final ValueChanged<SavedTraining> onSelected;

  @override
  State<SpeedFitAttemptPager> createState() => _SpeedFitAttemptPagerState();
}

class _SpeedFitAttemptPagerState extends State<SpeedFitAttemptPager> {
  late final PageController _pages = PageController(
    initialPage: widget.selected,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final SavedTraining shown = widget.attempts[widget.selected];
    return ChartSection(
      title: context.l10n.speedFitAttemptOf(
        widget.selected + 1,
        widget.attempts.length,
      ),
      trailing: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          speedFitClock(shown.duration),
          style: TextStyle(
            fontFamily: AppFonts.display,
            fontSize: 24,
            height: 1.2,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: palette.amber,
          ),
        ),
      ),
      opensFullScreen: shown.samples.isNotEmpty,
      // The page itself leaves room for the bubble, because it clips.
      plotGap: 0,
      plot: (BuildContext context, {required bool expanded}) =>
          expanded ? _chart(shown, expanded: true) : _pager(palette),
    );
  }

  Widget _chart(SavedTraining attempt, {required bool expanded}) {
    return TrainingSummaryChart(
      samples: attempt.samples,
      zones: widget.zones,
      startedAt: attempt.startedAt,
      endedAt: attempt.recordedUntil,
      expanded: expanded,
      dragsCursor: expanded,
    );
  }

  Widget _pager(AppPalette palette) {
    return Column(
      children: <Widget>[
        SizedBox(
          height: TrainingSummaryChart.bubbleRoom + TimeChart.height,
          child: PageView.builder(
            controller: _pages,
            itemCount: widget.attempts.length,
            onPageChanged: (int index) =>
                widget.onSelected(widget.attempts[index]),
            itemBuilder: (BuildContext context, int index) {
              final SavedTraining attempt = widget.attempts[index];
              if (attempt.samples.isEmpty) {
                return Center(
                  child: Text(
                    context.l10n.speedFitNoPulse,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return Align(
                alignment: Alignment.bottomCenter,
                child: _chart(attempt, expanded: false),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: <Widget>[
              for (var index = 0; index < widget.attempts.length; index++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: index == widget.selected ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: index == widget.selected
                        ? palette.amber
                        : palette.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
