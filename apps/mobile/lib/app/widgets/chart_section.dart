import 'dart:async';

import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// One name in the legend of a chart.
class ChartLegendEntry {
  const ChartLegendEntry({required this.color, required this.label});

  /// The training before this one. Every chart draws it in the same gray.
  ChartLegendEntry.previous(BuildContext context)
    : color = previousCurveColor(AppPalette.of(context)),
      label = context.l10n.performancePrevious;

  final Color color;
  final String label;
}

/// Gray of the previous training, the same on every chart.
Color previousCurveColor(AppPalette palette) {
  return palette.onSurface.withValues(alpha: 0.4);
}

/// A block of a page under a line and a large title, without a card.
///
/// The line reaches both edges of the screen, so the parent gives no side
/// padding. The rest keeps the margins of the page.
class TitledSection extends StatelessWidget {
  const TitledSection({
    required this.title,
    required this.child,
    this.hint,
    this.actions = const <Widget>[],
    this.gap = 12,
    super.key,
  });

  final String title;
  final Widget child;

  /// One line below the title.
  final String? hint;

  /// Sit at the end of the title row.
  final List<Widget> actions;

  /// Space between the title and [child].
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppPalette.of(context).outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _SectionHeader(title: title, hint: hint, actions: actions),
          SizedBox(height: gap),
          child,
        ],
      ),
    );
  }
}

/// A chart with its title, full-screen button, and legend.
class ChartSection extends StatelessWidget {
  const ChartSection({
    required this.title,
    required this.plot,
    this.hint,
    this.trailing,
    this.legend = const <ChartLegendEntry>[],
    this.plotGap = 12,
    this.opensFullScreen = true,
    super.key,
  });

  final String title;

  /// One line that explains the curves. The full-screen page shows the
  /// figures of a point in its place.
  final String? hint;

  /// Sits between the title and the full-screen button.
  final Widget? trailing;

  /// Builds the chart. An expanded one fills the height of the full-screen
  /// page, the other one brings its own height.
  final Widget Function(BuildContext context, {required bool expanded}) plot;

  final List<ChartLegendEntry> legend;

  /// Space above the chart. The bubble with the value reaches into it.
  final double plotGap;

  final bool opensFullScreen;

  void _openFullScreen(BuildContext context) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (BuildContext context) => _FullScreenChart(chart: this),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return TitledSection(
      title: title,
      hint: hint,
      gap: plotGap,
      actions: <Widget>[
        ?trailing,
        if (opensFullScreen)
          IconButton(
            tooltip: context.l10n.chartFullScreen,
            onPressed: () => _openFullScreen(context),
            padding: EdgeInsets.zero,
            alignment: AlignmentDirectional.centerEnd,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            icon: Icon(Icons.fullscreen, color: palette.onSurface),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          plot(context, expanded: false),
          if (legend.isNotEmpty) _ChartLegend(entries: legend),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.actions, this.hint});

  final String title;
  final String? hint;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final String? hint = this.hint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 24,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: palette.onSurface,
                    ),
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ),
        if (hint != null)
          Text(
            hint,
            style: TextStyle(
              fontFamily: AppFonts.body,
              fontSize: 13,
              height: 18 / 13,
              color: palette.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.entries});

  final List<ChartLegendEntry> entries;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 14,
        runSpacing: 4,
        children: <Widget>[
          for (final ChartLegendEntry entry in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: entry.color,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 8),
                ),
                Flexible(
                  child: Text(
                    entry.label,
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 13,
                      height: 18 / 13,
                      color: palette.onSurface,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The same chart sideways, over the whole screen.
class _FullScreenChart extends StatefulWidget {
  const _FullScreenChart({required this.chart});

  final ChartSection chart;

  @override
  State<_FullScreenChart> createState() => _FullScreenChartState();
}

class _FullScreenChartState extends State<_FullScreenChart> {
  @override
  void initState() {
    super.initState();
    unawaited(AppOrientation.enterChart());
  }

  @override
  void dispose() {
    unawaited(AppOrientation.leaveChart());
    super.dispose();
  }

  /// Lock portrait before the detail screen underneath is visible again.
  void _leave() {
    unawaited(AppOrientation.leaveChart());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ChartSection chart = widget.chart;
    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _SectionHeader(
                title: chart.title,
                actions: <Widget>[
                  ?chart.trailing,
                  IconButton(
                    tooltip: context.l10n.chartClose,
                    onPressed: _leave,
                    padding: EdgeInsets.zero,
                    alignment: AlignmentDirectional.centerEnd,
                    icon: Icon(Icons.close, color: palette.onSurface),
                  ),
                ],
              ),
              Expanded(child: chart.plot(context, expanded: true)),
              if (chart.legend.isNotEmpty) _ChartLegend(entries: chart.legend),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the bubble says about one point of a chart.
class ChartReadout {
  const ChartReadout({required this.label, required this.value})
    : isOneLine = false;

  /// The label before the value. For a chart without a hint, where two lines
  /// would cover the title.
  const ChartReadout.oneLine({required this.label, required this.value})
    : isOneLine = true;

  final String label;
  final String value;
  final bool isOneLine;
}

/// One figure of the selected point, in the row above a full-screen chart.
class ChartFigure {
  const ChartFigure({
    required this.label,
    required this.value,
    this.widest = const <String>[],
    this.isPrevious = false,
  });

  final String label;
  final String value;

  /// The widest values this figure can have. They hold its place, so the next
  /// figures do not move with the cursor.
  final List<String> widest;

  /// Belongs to the training before this one.
  final bool isPrevious;
}

/// What a full-screen chart shows about its points.
class ChartFigures {
  const ChartFigures({required this.initialIndex, required this.of});

  /// The point selected until a finger picks another one.
  final int initialIndex;

  final List<ChartFigure> Function(int index) of;
}

/// Reads the values of a chart under a finger.
///
/// The value stays in a bubble above the chart while the finger moves, and
/// leaves with it. After a short tap it stays for [tapHold]. The bubble lies
/// over the content above the chart, so nothing moves when it appears.
///
/// With [figures], one point is always selected instead, and its values stand
/// in a row above the chart.
class ChartScrubber extends StatefulWidget {
  const ChartScrubber({
    required this.count,
    required this.xOf,
    required this.readoutOf,
    required this.builder,
    this.figures,
    this.dragsCursor = true,
    super.key,
  });

  /// Number of points.
  final int count;

  /// Horizontal place of a point in a chart of this size.
  final double Function(int index, Size size) xOf;

  final ChartReadout Function(int index) readoutOf;

  /// Draws the chart with the point under the finger, if there is one.
  final Widget Function(BuildContext context, int? selected) builder;

  final ChartFigures? figures;

  /// A horizontal drag moves the cursor. Off where it turns pages: there a
  /// tap, or a drag after a long press, reads the values.
  final bool dragsCursor;

  static const Duration tapHold = Duration(milliseconds: 1500);

  @override
  State<ChartScrubber> createState() => _ChartScrubberState();
}

class _ChartScrubberState extends State<ChartScrubber> {
  late int? _index = widget.figures?.initialIndex;
  Timer? _hold;

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  void _show(Offset local, Size size) {
    _hold?.cancel();
    if (widget.count == 0) {
      return;
    }
    var best = 0;
    var bestDistance = double.infinity;
    for (var index = 0; index < widget.count; index++) {
      final double distance = (local.dx - widget.xOf(index, size)).abs();
      if (distance < bestDistance) {
        best = index;
        bestDistance = distance;
      }
    }
    if (best != _index) {
      setState(() => _index = best);
    }
  }

  void _hide() {
    _hold?.cancel();
    if (_index != null && widget.figures == null) {
      setState(() => _index = null);
    }
  }

  void _hideAfterTap() {
    _hold?.cancel();
    _hold = Timer(ChartScrubber.tapHold, _hide);
  }

  @override
  Widget build(BuildContext context) {
    final int? index = _index;
    final int? selected = index != null && index < widget.count ? index : null;
    final ChartFigures? figures = widget.figures;
    if (figures == null) {
      return _chart(selected);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (selected != null) _FigureRow(figures: figures.of(selected)),
        const SizedBox(height: 10),
        Expanded(child: _chart(selected)),
      ],
    );
  }

  Widget _chart(int? selected) {
    final bool drags = widget.dragsCursor;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = constraints.biggest;
        return Listener(
          // The system took the finger, for example with a back gesture.
          onPointerCancel: (_) => _hide(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails details) =>
                _show(details.localPosition, size),
            onTapUp: (_) => _hideAfterTap(),
            // A drag, a long press, or a scroll took over.
            onTapCancel: _hide,
            onLongPressStart: (LongPressStartDetails details) =>
                _show(details.localPosition, size),
            onLongPressMoveUpdate: (LongPressMoveUpdateDetails details) =>
                _show(details.localPosition, size),
            onLongPressEnd: (_) => _hide(),
            onHorizontalDragStart: drags
                ? (DragStartDetails details) =>
                      _show(details.localPosition, size)
                : null,
            onHorizontalDragUpdate: drags
                ? (DragUpdateDetails details) =>
                      _show(details.localPosition, size)
                : null,
            onHorizontalDragEnd: drags ? (_) => _hide() : null,
            child: Stack(
              clipBehavior: Clip.none,
              fit: StackFit.expand,
              children: <Widget>[
                widget.builder(context, selected),
                if (selected != null && widget.figures == null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomSingleChildLayout(
                        delegate: _BubbleLayout(x: widget.xOf(selected, size)),
                        child: _Bubble(readout: widget.readoutOf(selected)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The figures of the selected point side by side, scaled down where they do
/// not fit.
class _FigureRow extends StatelessWidget {
  const _FigureRow({required this.figures});

  final List<ChartFigure> figures;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      // Larger figures would take the height of the chart.
      maxScaleFactor: 1.2,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 32,
          children: <Widget>[
            for (final ChartFigure figure in figures) _Figure(figure: figure),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.figure});

  final ChartFigure figure;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TextStyle style = TextStyle(
      fontFamily: AppFonts.display,
      // The display font has no arrow.
      fontFamilyFallback: const <String>[AppFonts.body],
      fontSize: 26,
      height: 32 / 26,
      fontWeight: FontWeight.w600,
      color: palette.onSurface.withValues(alpha: figure.isPrevious ? 0.6 : 1),
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          figure.label,
          style: TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w600,
            color: palette.onSurfaceVariant,
          ),
        ),
        Stack(
          children: <Widget>[
            for (final String value in figure.widest)
              Visibility.maintain(
                visible: false,
                child: ExcludeSemantics(child: Text(value, style: style)),
              ),
            // Numbers and signs keep their order in Arabic.
            Text(figure.value, textDirection: TextDirection.ltr, style: style),
          ],
        ),
      ],
    );
  }
}

/// Centers the bubble on the cursor and keeps it between the chart's edges.
class _BubbleLayout extends SingleChildLayoutDelegate {
  const _BubbleLayout({required this.x});

  final double x;

  /// Distance from the top of the chart to the lower edge of the bubble.
  static const double _bottom = 15;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(maxWidth: constraints.maxWidth);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return Offset(
      (x - childSize.width / 2).clamp(0.0, size.width - childSize.width),
      _bottom - childSize.height,
    );
  }

  @override
  bool shouldRelayout(_BubbleLayout oldDelegate) {
    return oldDelegate.x != x;
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.readout});

  final ChartReadout readout;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Widget label = Text(
      readout.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: AppFonts.body,
        fontSize: 13,
        height: 18 / 13,
        color: palette.canvas,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
    final Widget value = Text(
      // After an Arabic unit, the mark keeps the next number in its place.
      Directionality.of(context) == TextDirection.rtl
          ? readout.value.replaceAll(' · ', ' \u200E· ')
          : readout.value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textDirection: TextDirection.ltr,
      style: TextStyle(
        fontFamily: AppFonts.display,
        // The display font has no arrow.
        fontFamilyFallback: const <String>[AppFonts.body],
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
        color: palette.canvas,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );
    return MediaQuery.withClampedTextScaling(
      // A larger bubble would cover the title.
      maxScaleFactor: 1.2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.onSurface,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: readout.isOneLine ? 3 : 4,
          ),
          child: readout.isOneLine
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: <Widget>[
                    Flexible(child: label),
                    value,
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[label, value],
                ),
        ),
      ),
    );
  }
}

/// Measures and labels of a chart over time. The numbers of the vertical axis
/// stand beside the curves, the times below them.
abstract final class TimeChart {
  static const double height = 236;

  /// Room for the numbers of the vertical axis.
  static const double _left = 36;

  /// Gap between the curves and the numbers on their right.
  static const double _rightGap = 4;

  /// Area of the curves. [right] is the room for a second vertical axis.
  static Rect plotOf(Size size, {double right = 0}) {
    return Rect.fromLTRB(_left, 22, size.width - right, size.height - 28);
  }

  /// Corners of the area of the curves.
  static RRect frameOf(Rect plot) {
    return RRect.fromRectAndRadius(plot, const Radius.circular(8));
  }

  /// Length of the time axis, never empty.
  static Duration span(DateTime startedAt, DateTime endedAt) {
    final Duration span = endedAt.difference(startedAt);
    return span <= Duration.zero ? const Duration(seconds: 1) : span;
  }

  static double x(Rect plot, Duration elapsed, Duration span) {
    final double fraction = elapsed.inMicroseconds / span.inMicroseconds;
    return plot.left + fraction.clamp(0.0, 1.0) * plot.width;
  }

  /// The unit above a vertical axis.
  static void paintUnit(
    Canvas canvas,
    Rect plot,
    AppPalette palette,
    String unit, {
    bool atRight = false,
  }) {
    _label(unit, palette).paint(canvas, _beside(plot, 2, atRight: atRight));
  }

  /// A number of a vertical axis, with its middle at [y].
  static void paintValue(
    Canvas canvas,
    Rect plot,
    AppPalette palette,
    String value, {
    required double y,
    bool atRight = false,
  }) {
    _label(
      value,
      palette,
    ).paint(canvas, _beside(plot, y - 7, atRight: atRight));
  }

  static Offset _beside(Rect plot, double top, {required bool atRight}) {
    return Offset(atRight ? plot.right + _rightGap : 0, top);
  }

  /// [labels] at equal distances below the curves. The last one stays inside
  /// [width].
  static void paintTimes(
    Canvas canvas,
    Rect plot,
    AppPalette palette,
    List<String> labels, {
    required double width,
  }) {
    for (final (int index, String value) in labels.indexed) {
      final TextPainter label = _label(value, palette);
      final double center =
          plot.left + plot.width * index / (labels.length - 1);
      final double left = (center - label.width / 2).clamp(
        0.0,
        width - label.width,
      );
      label.paint(canvas, Offset(left, plot.bottom + 6));
    }
  }

  static TextPainter _label(String value, AppPalette palette) {
    return TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: AppFonts.body,
          color: palette.onSurface,
          fontSize: 11,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }
}
