import 'package:fch_design/fch_design.dart';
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

  @override
  Widget build(BuildContext context) {
    if (widget.layout == TrainingPlanReaderLayout.continuous) {
      return _TrainingPlanContinuous(document: widget.document);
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
                          return _LeadingPageScroll(child: widget.leadingPage!);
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
                          padding: const EdgeInsets.fromLTRB(
                            14,
                            8,
                            kPlanContentRightPadding,
                            8,
                          ),
                          child: _PlanPagedPageScroll(
                            blocks: blocks,
                            palette: palette,
                            onLeadingPageLink: widget.leadingPage == null
                                ? null
                                : () => _goToPage(0),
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
  const _TrainingPlanContinuous({required this.document});

  final TrainingPlanDocument document;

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
      sections.add(PlanPageBody(blocks: blocks, palette: palette));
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

/// One screen of the paged reader; scrolls when blocks exceed the viewport.
class _PlanPagedPageScroll extends StatelessWidget {
  const _PlanPagedPageScroll({
    required this.blocks,
    required this.palette,
    this.onLeadingPageLink,
  });

  final List<TrainingPlanBlock> blocks;
  final AppPalette palette;
  final VoidCallback? onLeadingPageLink;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: PlanPageBody(
        blocks: blocks,
        palette: palette,
        onLeadingPageLink: onLeadingPageLink,
      ),
    );
  }
}

/// Scroll around the interactive page. Its right inset covers the whole touch
/// width of the rail, so a tap on a field never jumps to another page.
class _LeadingPageScroll extends StatelessWidget {
  const _LeadingPageScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const PageStorageKey<String>('leading-page'),
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 8, kPlanRailHitWidth, 8),
      child: child,
    );
  }
}

class PlanPageBody extends StatelessWidget {
  const PlanPageBody({
    required this.blocks,
    required this.palette,
    this.onLeadingPageLink,
    super.key,
  });

  final List<TrainingPlanBlock> blocks;
  final AppPalette palette;

  /// Opens the leading page. Null hides the blocks that link to it.
  final VoidCallback? onLeadingPageLink;

  @override
  Widget build(BuildContext context) {
    if (blocks.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < blocks.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 8),
          PlanBlockWidget(
            block: blocks[i],
            palette: palette,
            onLeadingPageLink: onLeadingPageLink,
          ),
        ],
      ],
    );
  }
}

Widget _maybeHighlighted({
  required bool highlight,
  required AppPalette palette,
  required Widget child,
}) {
  if (!highlight) {
    return child;
  }
  return DecoratedBox(
    decoration: BoxDecoration(color: const Color(0x4522C55E)),
    child: child,
  );
}

class PlanBlockWidget extends StatelessWidget {
  const PlanBlockWidget({
    required this.block,
    required this.palette,
    this.onLeadingPageLink,
    super.key,
  });

  final TrainingPlanBlock block;
  final AppPalette palette;
  final VoidCallback? onLeadingPageLink;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    switch (block.type) {
      case TrainingPlanBlock.leadingPageLinkType:
        final VoidCallback? onLink = onLeadingPageLink;
        if (onLink == null) {
          return const SizedBox.shrink();
        }
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(onPressed: onLink, child: Text(block.text)),
        );
      case 'heading':
        return _maybeHighlighted(
          highlight: block.highlight,
          palette: palette,
          child: Text(
            block.text,
            style: _headingStyle(text, block.level)?.copyWith(
              color: block.level <= 2 ? palette.onSurface : palette.gold,
            ),
          ),
        );
      case 'continuation':
        return Text(
          block.text,
          style: text.labelSmall?.copyWith(
            fontFamily: AppFonts.display,
            color: palette.gold,
            letterSpacing: 1.2,
          ),
        );
      case 'paragraph':
        if (block.parts.isNotEmpty) {
          return Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final TrainingPlanInlinePart part in block.parts)
                if (part.type == 'chip')
                  PlanAppChip(label: part.text, palette: palette)
                else if (part.text.isNotEmpty)
                  _maybeHighlighted(
                    highlight: part.type == 'change' || block.highlight,
                    palette: palette,
                    child: Text(
                      part.text,
                      style: text.bodyMedium?.copyWith(
                        color: palette.onSurface,
                        height: 1.45,
                      ),
                    ),
                  ),
            ],
          );
        }
        return _maybeHighlighted(
          highlight: block.highlight,
          palette: palette,
          child: Text(
            block.text,
            style: text.bodyMedium?.copyWith(
              color: palette.onSurface,
              height: 1.45,
            ),
          ),
        );
      case 'table':
        return PlanTable(block: block, palette: palette);
      case 'card':
        return PlanCard(block: block, palette: palette);
      case 'placeholder':
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: palette.amber.withValues(alpha: 0.55)),
          ),
          child: Text(
            block.text,
            style: text.bodySmall?.copyWith(color: palette.onSurfaceVariant),
          ),
        );
      default:
        if (block.text.isEmpty) {
          return const SizedBox.shrink();
        }
        return Text(
          block.text,
          style: text.bodyMedium?.copyWith(color: palette.onSurface),
        );
    }
  }

  TextStyle? _headingStyle(TextTheme text, int level) {
    switch (level) {
      case 1:
        return text.headlineSmall?.copyWith(
          fontFamily: AppFonts.display,
          letterSpacing: 0.5,
        );
      case 2:
        return text.titleMedium?.copyWith(
          fontFamily: AppFonts.display,
          letterSpacing: 0.4,
        );
      case 3:
        return text.titleSmall?.copyWith(
          fontFamily: AppFonts.display,
          letterSpacing: 0.3,
        );
      default:
        return text.labelLarge?.copyWith(
          fontFamily: AppFonts.display,
          letterSpacing: 1,
        );
    }
  }
}

class PlanAppChip extends StatelessWidget {
  const PlanAppChip({required this.label, required this.palette, super.key});

  final String label;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.amber,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontFamily: AppFonts.display,
          color: palette.onAmber,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class PlanCard extends StatelessWidget {
  const PlanCard({required this.block, required this.palette, super.key});

  final TrainingPlanBlock block;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final bool night = palette.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: hudCardDecoration(accent: palette.amber, night: night),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (block.title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  block.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontFamily: AppFonts.display,
                    color: palette.onSurface,
                  ),
                ),
              ),
            for (final String item in block.items)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PlanTable extends StatelessWidget {
  const PlanTable({required this.block, required this.palette, super.key});

  final TrainingPlanBlock block;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final TextStyle headerStyle = Theme.of(context).textTheme.labelSmall!
        .copyWith(
          fontFamily: AppFonts.display,
          color: palette.gold,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
        );
    final TextStyle cellStyle = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(color: palette.onSurface, height: 1.35);
    final int cols = block.columns.isNotEmpty
        ? block.columns.length
        : (block.rows.isEmpty ? 0 : block.rows.first.length);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Table(
          columnWidths: <int, TableColumnWidth>{
            for (int i = 0; i < cols; i++) i: const FlexColumnWidth(),
          },
          children: <TableRow>[
            if (block.columns.isNotEmpty)
              TableRow(
                children: <Widget>[
                  for (final String col in block.columns)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                      child: Text(col, style: headerStyle),
                    ),
                ],
              ),
            for (final List<String> row in block.rows)
              TableRow(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: palette.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                ),
                children: <Widget>[
                  for (int i = 0; i < cols; i++)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                      child: Text(
                        i < row.length ? row[i] : '',
                        style: cellStyle,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
