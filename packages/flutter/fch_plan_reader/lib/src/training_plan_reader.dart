import 'dart:async';

import 'package:fch_design/fch_design.dart';
import 'package:fch_plan_reader/src/plan_block_widgets.dart';
import 'package:fch_plan_reader/src/plan_chapter_colors.dart';
import 'package:fch_plan_reader/src/plan_chapter_rail.dart';
import 'package:fch_plan_reader/src/plan_page_blocks.dart';
import 'package:fch_plan_reader/src/training_plan.dart';
import 'package:flutter/material.dart';

/// How the admin console and app present the same [TrainingPlanDocument].
enum TrainingPlanReaderLayout {
  /// One full screen per page with a vertical chapter rail (phone default).
  paged,

  /// All pages in one scroll without page breaks (authoring preview).
  continuous,
}

class TrainingPlanReader extends StatefulWidget {
  const TrainingPlanReader({
    required this.document,
    this.layout = TrainingPlanReaderLayout.paged,
    this.titleBarLeading,
    this.titleBarTrailing,
    this.onScrollNotification,
    this.onContentTap,
    this.onPageIndexChanged,
    this.leadingPage,
    this.leadingPageTitle = '',
    this.onOpenLink,
    super.key,
  });

  final TrainingPlanDocument document;
  final TrainingPlanReaderLayout layout;

  /// Shown in the sticky chapter bar, immediately left of the page counter.
  final Widget? titleBarLeading;

  /// Shown at the far right of the chapter bar. The page counter sits to its left.
  final Widget? titleBarTrailing;

  /// Called for inner content scroll and vertical page changes (any depth).
  final void Function(ScrollNotification notification)? onScrollNotification;

  /// Tap on the reading area (does not block scrolling).
  final VoidCallback? onContentTap;

  /// Vertical page swipe in the paged layout.
  final void Function(int previousPage, int newPage)? onPageIndexChanged;

  /// Interactive page shown before the plan in the paged layout. It scrolls
  /// inside the reader, and taps on it do not call [onContentTap].
  final Widget? leadingPage;

  /// Chapter title of [leadingPage] in the title bar and on the rail.
  final String leadingPageTitle;

  /// Opens a web page from the text. Null shows links and sources as text.
  final ValueChanged<Uri>? onOpenLink;

  @override
  State<TrainingPlanReader> createState() => _TrainingPlanReaderState();
}

class _TrainingPlanReaderState extends State<TrainingPlanReader> {
  late final PageController _pageController;
  late TrainingPlanDocument _document;
  var _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _document = _shownDocument();
  }

  @override
  void didUpdateWidget(covariant TrainingPlanReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.document != widget.document ||
        oldWidget.leadingPageTitle != widget.leadingPageTitle ||
        (oldWidget.leadingPage == null) != (widget.leadingPage == null)) {
      _document = _shownDocument();
    }
  }

  /// The leading page is counted as page one, so the counter and the rail
  /// work with the same page numbers as the page view.
  TrainingPlanDocument _shownDocument() {
    return widget.leadingPage == null
        ? widget.document
        : widget.document.withLeadingPage(title: widget.leadingPageTitle);
  }

  bool _isLeadingPage(int index) => widget.leadingPage != null && index == 0;

  void _handleContentTap() {
    if (!_isLeadingPage(_currentPage)) {
      widget.onContentTap?.call();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _chromeHooks =>
      widget.onScrollNotification != null ||
      widget.onContentTap != null ||
      widget.onPageIndexChanged != null;

  void _handleScrollNotification(ScrollNotification notification) {
    if (widget.onScrollNotification == null) {
      return;
    }
    final ScrollNotification n = notification;
    // A wide table or a text field scrolling sideways is not reading.
    if (n.metrics.axis != Axis.vertical) {
      return;
    }
    if (n is ScrollUpdateNotification ||
        n is ScrollEndNotification ||
        n is UserScrollNotification) {
      widget.onScrollNotification!(n);
    }
  }

  void _goToPage(int index) {
    if (index < 0 || index >= _document.pages.length) {
      return;
    }
    if (_pageController.hasClients) {
      _pageController.jumpToPage(index);
    }
    setState(() => _currentPage = index);
  }

  void _turnPage(int step) {
    final int next = _currentPage + step;
    if (next < 0 || next >= _document.pages.length) {
      return;
    }
    unawaited(
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  /// Button to the page after [index], named by its first heading.
  Widget? _nextPageButton(int index) {
    if (index + 1 >= _document.pages.length) {
      return null;
    }
    final String title = _document.pages[index + 1].blocks
        .firstWhere(
          (TrainingPlanBlock block) => block.type == 'heading',
          orElse: () => TrainingPlanBlock(
            type: 'heading',
            text: _document.chapterForPage(index + 1)?.title ?? '',
          ),
        )
        .text;
    return OutlinedButton(
      onPressed: () => _turnPage(1),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(title)),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_downward, size: 18),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.layout == TrainingPlanReaderLayout.continuous) {
      return _TrainingPlanContinuous(
        document: widget.document,
        onOpenLink: widget.onOpenLink,
      );
    }
    final AppPalette palette = AppPalette.of(context);
    final TrainingPlanDocument doc = _document;
    final List<TrainingPlanChapter> chapters = doc.chapters.isNotEmpty
        ? doc.chapters
        : <TrainingPlanChapter>[
            TrainingPlanChapter(
              id: 'all',
              title: doc.title.isNotEmpty ? doc.title : 'Plán',
              group: 0,
              startPage: 0,
              pageCount: doc.pages.length,
            ),
          ];

    final TrainingPlanChapter? chapter = doc.chapterForPage(_currentPage);
    final String chapterTitle = chapter?.title ?? doc.title;
    final int chapterGroup = chapter?.group ?? 0;
    final Brightness brightness = Theme.of(context).brightness;
    final Color chapterAccent = chapterGroup == 0
        ? PlanChapterColors.introMarkerColor(brightness)
        : PlanChapterColors.forGroup(chapterGroup);

    return ColoredBox(
      color: palette.canvas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PlanChapterTitleBar(
            title: chapterTitle,
            pageNumber: _currentPage + 1,
            pageCount: doc.pages.length,
            accent: chapterAccent,
            palette: palette,
            leading: widget.titleBarLeading,
            trailing: widget.titleBarTrailing,
          ),
          Expanded(
            child: _PlanReadingTouchLayer(
              onTap: _handleContentTap,
              enabled: widget.onContentTap != null,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  NotificationListener<ScrollNotification>(
                    onNotification: (ScrollNotification notification) {
                      if (_chromeHooks) {
                        _handleScrollNotification(notification);
                      }
                      return false;
                    },
                    child: PageView.builder(
                      controller: _pageController,
                      scrollDirection: Axis.vertical,
                      physics: const PageScrollPhysics(
                        parent: ClampingScrollPhysics(),
                      ),
                      itemCount: doc.pages.length,
                      onPageChanged: (int index) {
                        widget.onPageIndexChanged?.call(_currentPage, index);
                        setState(() => _currentPage = index);
                      },
                      itemBuilder: (BuildContext context, int index) {
                        if (_isLeadingPage(index)) {
                          return _LeadingPageScroll(
                            nextPageButton: _nextPageButton(index),
                            child: widget.leadingPage!,
                          );
                        }
                        final TrainingPlanChapter? pageChapter = doc
                            .chapterForPage(index);
                        final String pageChapterTitle =
                            pageChapter?.title ?? chapterTitle;
                        final List<TrainingPlanBlock> blocks =
                            planBlocksWithoutDuplicateChapterTitle(
                              doc.pages[index].blocks,
                              pageChapterTitle,
                            );
                        return Padding(
                          padding: const EdgeInsets.only(
                            left: 14,
                            right: kPlanContentRightPadding,
                          ),
                          child: _PlanPagedPageScroll(
                            blocks: blocks,
                            palette: palette,
                            onLeadingPageLink: widget.leadingPage == null
                                ? null
                                : () => _goToPage(0),
                            onOpenLink: widget.onOpenLink,
                            nextPageButton: _nextPageButton(index),
                            onTurnPage: _turnPage,
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    right: -MediaQuery.paddingOf(context).right,
                    top: 0,
                    bottom: 0,
                    width:
                        kPlanRailHitWidth + MediaQuery.paddingOf(context).right,
                    child: PlanChapterRail(
                      chapters: chapters,
                      pageCount: doc.pages.length,
                      currentPage: _currentPage,
                      groupColor: PlanChapterColors.forGroup,
                      onPageSelected: _goToPage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainingPlanContinuous extends StatelessWidget {
  const _TrainingPlanContinuous({required this.document, this.onOpenLink});

  final TrainingPlanDocument document;
  final ValueChanged<Uri>? onOpenLink;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TrainingPlanDocument doc = document;
    final Brightness brightness = Theme.of(context).brightness;
    final List<Widget> sections = <Widget>[];
    String? previousChapterId;
    for (var pageIndex = 0; pageIndex < doc.pages.length; pageIndex++) {
      final TrainingPlanChapter? pageChapter = doc.chapterForPage(pageIndex);
      final String pageChapterTitle = pageChapter?.title ?? doc.title;
      if (pageChapter != null && pageChapter.id != previousChapterId) {
        previousChapterId = pageChapter.id;
        final int chapterGroup = pageChapter.group;
        final Color accent = chapterGroup == 0
            ? PlanChapterColors.introMarkerColor(brightness)
            : PlanChapterColors.forGroup(chapterGroup);
        sections.add(
          Padding(
            padding: EdgeInsets.only(top: pageIndex == 0 ? 4 : 20, bottom: 8),
            child: _ContinuousChapterHeader(
              title: pageChapterTitle,
              accent: accent,
              palette: palette,
            ),
          ),
        );
      }
      final List<TrainingPlanBlock> blocks =
          planBlocksWithoutDuplicateChapterTitle(
            doc.pages[pageIndex].blocks,
            pageChapterTitle,
          );
      sections.add(
        PlanPageBody(blocks: blocks, palette: palette, onOpenLink: onOpenLink),
      );
      if (pageIndex < doc.pages.length - 1) {
        sections.add(const SizedBox(height: 16));
      }
    }

    return ColoredBox(
      color: palette.canvas,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                14,
                8,
                kPlanContentRightPadding,
                16,
              ),
              children: sections,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinuousChapterHeader extends StatelessWidget {
  const _ContinuousChapterHeader({
    required this.title,
    required this.accent,
    required this.palette,
  });

  final String title;
  final Color accent;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 4,
          height: 36,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontFamily: AppFonts.display,
              color: palette.onSurface,
              letterSpacing: 0.5,
              height: 1.2,
            ),
          ),
        ),
      ],
    );
  }
}

class PlanChapterTitleBar extends StatelessWidget {
  const PlanChapterTitleBar({
    required this.title,
    required this.pageNumber,
    required this.pageCount,
    required this.accent,
    required this.palette,
    this.leading,
    this.trailing,
    super.key,
  });

  static const double _minBarHeight = 56;
  static const double _markerHeight = 40;
  static const double _barGap = 8;
  static const double _trailingRightPadding = 12;

  final String title;
  final int pageNumber;
  final int pageCount;
  final Color accent;
  final AppPalette palette;

  /// Shown immediately left of the page counter.
  final Widget? leading;

  /// Shown at the far right. The page counter sits immediately to its left.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final double titleFontSize =
        (Theme.of(context).textTheme.titleSmall?.fontSize ?? 14) + 2;
    final double pageFontSize =
        (Theme.of(context).textTheme.labelSmall?.fontSize ?? 11) + 4;
    final TextStyle titleStyle = Theme.of(context).textTheme.titleSmall!
        .copyWith(
          fontFamily: AppFonts.display,
          color: palette.onSurface,
          fontSize: titleFontSize,
          letterSpacing: 0.5,
          height: 1.2,
        );
    final TextStyle pageStyle = Theme.of(context).textTheme.labelSmall!
        .copyWith(
          fontFamily: AppFonts.display,
          color: palette.onSurfaceVariant,
          fontSize: pageFontSize,
          letterSpacing: 0.6,
        );

    return Material(
      color: palette.shell,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: _minBarHeight),
          padding: const EdgeInsets.fromLTRB(14, 8, _trailingRightPadding, 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: palette.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 4,
                height: _markerHeight,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              if (leading != null) ...<Widget>[
                const SizedBox(width: _barGap),
                leading!,
              ],
              const SizedBox(width: _barGap),
              Text(
                '$pageNumber / $pageCount',
                textAlign: TextAlign.right,
                style: pageStyle,
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: _barGap),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Tap without competing with scroll gestures (lightweight [Listener]).
class _PlanReadingTouchLayer extends StatefulWidget {
  const _PlanReadingTouchLayer({
    required this.child,
    required this.enabled,
    this.onTap,
  });

  final Widget child;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  State<_PlanReadingTouchLayer> createState() => _PlanReadingTouchLayerState();
}

class _PlanReadingTouchLayerState extends State<_PlanReadingTouchLayer> {
  Offset? _pointerDown;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || widget.onTap == null) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (PointerDownEvent event) {
        _pointerDown = event.position;
      },
      onPointerUp: (PointerUpEvent event) {
        final Offset? origin = _pointerDown;
        _pointerDown = null;
        if (origin == null) {
          return;
        }
        if ((event.position - origin).distanceSquared <= 20 * 20) {
          widget.onTap!();
        }
      },
      onPointerCancel: (_) => _pointerDown = null,
      child: widget.child,
    );
  }
}

/// Lets the end of a page scroll above the tab bar floating over it.
const double _pageBottomSpace = 96;

/// One screen of the paged reader; scrolls when blocks exceed the viewport.
///
/// A scrolling page keeps the drag for itself, so a new drag past the end it
/// rests on turns the page.
class _PlanPagedPageScroll extends StatefulWidget {
  const _PlanPagedPageScroll({
    required this.blocks,
    required this.palette,
    required this.onTurnPage,
    this.nextPageButton,
    this.onLeadingPageLink,
    this.onOpenLink,
  });

  final List<TrainingPlanBlock> blocks;
  final AppPalette palette;

  /// Called with 1 for the next page and -1 for the previous one.
  final ValueChanged<int> onTurnPage;
  final Widget? nextPageButton;
  final VoidCallback? onLeadingPageLink;
  final ValueChanged<Uri>? onOpenLink;

  @override
  State<_PlanPagedPageScroll> createState() => _PlanPagedPageScrollState();
}

class _PlanPagedPageScrollState extends State<_PlanPagedPageScroll> {
  static const double _turnDistance = 60;

  double _draggedPast = 0;
  bool _startedAtTop = false;
  bool _startedAtEnd = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (notification is ScrollStartNotification) {
      _draggedPast = 0;
      _startedAtTop = notification.metrics.extentBefore == 0;
      _startedAtEnd = notification.metrics.extentAfter == 0;
    } else if (notification is OverscrollNotification &&
        notification.dragDetails != null) {
      _draggedPast += notification.overscroll;
    } else if (notification is ScrollEndNotification) {
      final double dragged = _draggedPast;
      _draggedPast = 0;
      if (_startedAtEnd && dragged >= _turnDistance) {
        widget.onTurnPage(1);
      } else if (_startedAtTop && dragged <= -_turnDistance) {
        widget.onTurnPage(-1);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final Widget? next = widget.nextPageButton;
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.only(top: 12, bottom: _pageBottomSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PlanPageBody(
              blocks: widget.blocks,
              palette: widget.palette,
              onLeadingPageLink: widget.onLeadingPageLink,
              onOpenLink: widget.onOpenLink,
            ),
            if (next != null) ...<Widget>[const SizedBox(height: 28), next],
          ],
        ),
      ),
    );
  }
}

/// Scroll around the interactive page. Its right inset covers the whole touch
/// width of the rail, so a tap on a field never jumps to another page.
class _LeadingPageScroll extends StatelessWidget {
  const _LeadingPageScroll({required this.child, this.nextPageButton});

  final Widget child;
  final Widget? nextPageButton;

  @override
  Widget build(BuildContext context) {
    final Widget? next = nextPageButton;
    return SingleChildScrollView(
      key: const PageStorageKey<String>('leading-page'),
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        14,
        8,
        kPlanRailHitWidth,
        _pageBottomSpace,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          child,
          if (next != null) ...<Widget>[const SizedBox(height: 28), next],
        ],
      ),
    );
  }
}
