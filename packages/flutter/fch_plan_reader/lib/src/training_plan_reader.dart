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
    super.key,
  });

  final TrainingPlanDocument document;
  final TrainingPlanReaderLayout layout;

  @override
  State<TrainingPlanReader> createState() => _TrainingPlanReaderState();
}

class _TrainingPlanReaderState extends State<TrainingPlanReader> {
  late final PageController _pageController;
  var _currentPage = 0;
  var _pageScrollActive = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (index < 0 || index >= widget.document.pages.length) {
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
    final TrainingPlanDocument doc = widget.document;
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
          ),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification notification) {
                    if (notification.depth != 0) {
                      return false;
                    }
                    if (notification is ScrollStartNotification) {
                      if (!_pageScrollActive) {
                        setState(() => _pageScrollActive = true);
                      }
                    } else if (notification is ScrollEndNotification) {
                      if (_pageScrollActive) {
                        setState(() => _pageScrollActive = false);
                      }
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
                  onPageChanged: (int index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (BuildContext context, int index) {
                    final TrainingPlanChapter? pageChapter =
                        doc.chapterForPage(index);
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
                      child: PlanPageBody(
                        blocks: blocks,
                        palette: palette,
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
                    pageScrollActive: _pageScrollActive,
                  ),
                ),
              ],
            ),
          ),
          PlanLicenseBar(text: doc.license, palette: palette),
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
            padding: EdgeInsets.only(
              top: pageIndex == 0 ? 4 : 20,
              bottom: 8,
            ),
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
        PlanPageBody(blocks: blocks, palette: palette),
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
          PlanLicenseBar(text: doc.license, palette: palette),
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
    super.key,
  });

  final String title;
  final int pageNumber;
  final int pageCount;
  final Color accent;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.shell,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(
            14,
            10,
            kPlanContentRightPadding,
            10,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: palette.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontFamily: AppFonts.display,
                        color: palette.onSurface,
                        letterSpacing: 0.5,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '$pageNumber / $pageCount',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontFamily: AppFonts.display,
                        color: palette.onSurfaceVariant,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PlanLicenseBar extends StatelessWidget {
  const PlanLicenseBar({
    required this.text,
    required this.palette,
    super.key,
  });

  final String text;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.shell,
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: palette.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.onSurfaceVariant,
              letterSpacing: 0.6,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}

class PlanPageBody extends StatelessWidget {
  const PlanPageBody({
    required this.blocks,
    required this.palette,
    super.key,
  });

  final List<TrainingPlanBlock> blocks;
  final AppPalette palette;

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
          PlanBlockWidget(block: blocks[i], palette: palette),
        ],
      ],
    );
  }
}

class PlanBlockWidget extends StatelessWidget {
  const PlanBlockWidget({
    required this.block,
    required this.palette,
    super.key,
  });

  final TrainingPlanBlock block;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    switch (block.type) {
      case 'heading':
        return Text(
          block.text,
          style: _headingStyle(text, block.level)?.copyWith(
            color: block.level <= 2 ? palette.onSurface : palette.gold,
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
                  Text(
                    part.text,
                    style: text.bodyMedium?.copyWith(
                      color: palette.onSurface,
                      height: 1.45,
                    ),
                  ),
            ],
          );
        }
        return Text(
          block.text,
          style: text.bodyMedium?.copyWith(
            color: palette.onSurface,
            height: 1.45,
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
            border: Border.all(
              color: palette.amber.withValues(alpha: 0.55),
            ),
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
    final TextStyle cellStyle = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: palette.onSurface, height: 1.35);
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