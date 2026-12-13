import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/presentation/plan_chapter_colors.dart';
import 'package:flutter/material.dart';

const double kPlanRailVisualWidth = 15;
const double kPlanRailHitWidth = 50;
/// Space between plan body text and the colored rail.
const double kPlanRailContentGap = 10;

/// Right inset for plan text: gap + visible rail width (rail is flush to screen edge).
const double kPlanContentRightPadding =
    kPlanRailContentGap + kPlanRailVisualWidth;

class PlanChapterRail extends StatefulWidget {
  const PlanChapterRail({
    required this.chapters,
    required this.pageCount,
    required this.currentPage,
    required this.groupColor,
    required this.onPageSelected,
    this.showChapterHint = true,
    this.pageScrollActive = false,
    super.key,
  });

  final List<TrainingPlanChapter> chapters;
  final int pageCount;
  final int currentPage;
  final Color Function(int group) groupColor;
  final ValueChanged<int> onPageSelected;
  final bool showChapterHint;

  /// PageView is scrolling; show the chapter hint beside the rail thumb.
  final bool pageScrollActive;

  @override
  State<PlanChapterRail> createState() => _PlanChapterRailState();
}

class _PlanChapterRailState extends State<PlanChapterRail> {
  double? _dragLocalY;
  var _dragging = false;

  TrainingPlanChapter? _chapterAtPage(int page) {
    for (final TrainingPlanChapter ch in widget.chapters) {
      if (page >= ch.startPage && page < ch.startPage + ch.pageCount) {
        return ch;
      }
    }
    return widget.chapters.isEmpty ? null : widget.chapters.last;
  }

  int _pageAtLocalY(double y, double height) {
    if (widget.pageCount <= 1 || height <= 0) {
      return 0;
    }
    final double clamped = y.clamp(0.0, height);
    final int page = (clamped / height * widget.pageCount).floor();
    return page.clamp(0, widget.pageCount - 1);
  }

  void _updateDrag(double localY, double height) {
    final int page = _pageAtLocalY(localY, height);
    setState(() {
      _dragging = true;
      _dragLocalY = localY;
    });
    widget.onPageSelected(page);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color topChapterMarker =
        PlanChapterColors.introMarkerColor(Theme.of(context).brightness);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double height = constraints.maxHeight;
        final double thumbY = widget.pageCount <= 1
            ? height / 2
            : (widget.currentPage + 0.5) / widget.pageCount * height;
        final bool showHint =
            widget.showChapterHint && (_dragging || widget.pageScrollActive);
        final int pageForHint = _dragging
            ? _pageAtLocalY(_dragLocalY ?? thumbY, height)
            : widget.currentPage;
        final String? hintTitle = _chapterAtPage(pageForHint)?.title;
        final double hintAnchorY =
            _dragging ? (_dragLocalY ?? thumbY) : thumbY;

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerRight,
          children: <Widget>[
            if (showHint && hintTitle != null && hintTitle.isNotEmpty)
              Positioned(
                right: kPlanRailHitWidth + 6,
                top: hintAnchorY.clamp(36.0, height - 36) - 24,
                child: _ChapterHint(
                  title: hintTitle,
                  palette: palette,
                ),
              ),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragStart: (DragStartDetails details) {
                _updateDrag(details.localPosition.dy, height);
              },
              onVerticalDragUpdate: (DragUpdateDetails details) {
                _updateDrag(details.localPosition.dy, height);
              },
              onVerticalDragEnd: (_) {
                setState(() {
                  _dragging = false;
                  _dragLocalY = null;
                });
              },
              onTapDown: (TapDownDetails details) {
                final int page = _pageAtLocalY(details.localPosition.dy, height);
                widget.onPageSelected(page);
              },
              child: SizedBox(
                width: kPlanRailHitWidth,
                height: height,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: CustomPaint(
                    size: Size(kPlanRailHitWidth, height),
                    painter: _PlanChapterRailPainter(
                      chapters: widget.chapters,
                      pageCount: widget.pageCount,
                      currentPage: widget.currentPage,
                      thumbY: thumbY,
                      groupColor: widget.groupColor,
                      trackColor: palette.surfaceHighest,
                      topChapterMarker: topChapterMarker,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ChapterHint extends StatelessWidget {
  const _ChapterHint({
    required this.title,
    required this.palette,
  });

  final String title;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final bool night = palette.brightness == Brightness.dark;
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: (night ? palette.surfaceHigh : palette.surfaceLow).withValues(
          alpha: night ? 0.62 : 0.78,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: palette.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        title,
        textAlign: TextAlign.right,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontFamily: AppFonts.display,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          height: 1.25,
          color: palette.onSurface,
          letterSpacing: 0.35,
        ),
      ),
    );
  }
}

class _PlanChapterRailPainter extends CustomPainter {
  _PlanChapterRailPainter({
    required this.chapters,
    required this.pageCount,
    required this.currentPage,
    required this.thumbY,
    required this.groupColor,
    required this.trackColor,
    required this.topChapterMarker,
  });

  final List<TrainingPlanChapter> chapters;
  final int pageCount;
  final int currentPage;
  final double thumbY;
  final Color Function(int group) groupColor;
  final Color trackColor;
  final Color topChapterMarker;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double trackLeft = w - kPlanRailVisualWidth;
    final double cx = w - kPlanRailVisualWidth / 2;
    final Paint trackPaint = Paint()..isAntiAlias = true;

    if (chapters.isEmpty || pageCount == 0) {
      trackPaint.color = trackColor;
      canvas.drawRect(Rect.fromLTWH(trackLeft, 0, kPlanRailVisualWidth, h), trackPaint);
      return;
    }

    var y = 0.0;
    for (var i = 0; i < chapters.length; i++) {
      final TrainingPlanChapter ch = chapters[i];
      final double segH = ch.pageCount / pageCount * h;
      if (segH <= 0) {
        continue;
      }
      trackPaint.color =
          i == 0 ? topChapterMarker : groupColor(ch.group);
      // Flush rects — one continuous vertical bar flush to the screen edge.
      final double drawH = i == chapters.length - 1 ? h - y : segH;
      canvas.drawRect(
        Rect.fromLTWH(trackLeft, y, kPlanRailVisualWidth, drawH),
        trackPaint,
      );

      // Chapter ring on the shared edge between colored segments.
      final Color markerColor =
          i == 0 ? topChapterMarker : groupColor(ch.group);
      final Paint ring = Paint()
        ..color = markerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawCircle(Offset(cx, y), 5.5, ring);
      canvas.drawCircle(
        Offset(cx, y),
        2.5,
        Paint()..color = markerColor,
      );
      y += segH;
    }

    // Active page thumb
    final int group = _groupForPage(currentPage);
    final Color thumbColor =
        group == 0 ? topChapterMarker : groupColor(group);
    final Paint thumbFill = Paint()..color = thumbColor;
    final Paint thumbRing = Paint()
      ..color = group == 0
          ? groupColor(0).withValues(alpha: 0.45)
          : Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(Offset(cx, thumbY), 7, thumbFill);
    canvas.drawCircle(Offset(cx, thumbY), 7, thumbRing);
  }

  int _groupForPage(int page) {
    for (final TrainingPlanChapter ch in chapters) {
      if (page >= ch.startPage && page < ch.startPage + ch.pageCount) {
        return ch.group;
      }
    }
    return 0;
  }

  @override
  bool shouldRepaint(covariant _PlanChapterRailPainter oldDelegate) {
    return oldDelegate.currentPage != currentPage ||
        oldDelegate.thumbY != thumbY ||
        oldDelegate.chapters != chapters ||
        oldDelegate.topChapterMarker != topChapterMarker;
  }
}