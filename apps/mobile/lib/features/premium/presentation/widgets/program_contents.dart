import 'dart:async';
import 'dart:math' as math;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/premium/domain/program_reading.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

typedef OpenProgramPart = void Function(PlanOutlinePart part, int partPage);

const int _wordsPerMinute = 200;

/// A shorter chapter 0 is only a cover, which the reader shows above 1.1.
const int _coverWords = 100;

/// Contents of a training program: collapsed chapters with their parts, what
/// was read, and a way back to the reading.
class ProgramContents extends StatefulWidget {
  const ProgramContents({
    required this.outline,
    required this.reading,
    required this.quickStartChapters,
    required this.readerOpen,
    required this.onOpenPart,
    super.key,
  });

  final PlanOutline outline;
  final ProgramReading reading;

  /// How many numbered chapters are the quick start. 0 keeps one list.
  final int quickStartChapters;

  /// Whether the reader covers the contents.
  final bool readerOpen;
  final OpenProgramPart onOpenPart;

  @override
  State<ProgramContents> createState() => _ProgramContentsState();
}

class _ProgramContentsState extends State<ProgramContents> {
  static const Duration _revealTime = Duration(milliseconds: 250);
  static const double _tabBarSpace = 96;

  final ScrollController _scroll = ScrollController();
  final Map<String, GlobalKey> _rows = <String, GlobalKey>{};
  final GlobalKey _openParts = GlobalKey();

  /// Only one chapter is open, so the list stays short.
  String? _openChapter;

  @override
  void didUpdateWidget(covariant ProgramContents oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.readerOpen && !widget.readerOpen) {
      // Back from reading: the chapter just read is open.
      for (final PlanOutlineChapter chapter in widget.outline.chapters) {
        if (chapter.hasNumberedParts &&
            chapter.parts.any(
              (PlanOutlinePart part) => part.id == widget.reading.partId,
            )) {
          _openChapter = chapter.id;
          _revealOpenChapter();
        }
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  RenderBox? _boxOf(GlobalKey? key) {
    return key?.currentContext?.findRenderObject() as RenderBox?;
  }

  void _toggle(PlanOutlineChapter chapter) {
    final RenderBox? closing = _boxOf(_openParts);
    final RenderBox? tapped = _boxOf(_rows[chapter.id]);
    if (closing != null &&
        tapped != null &&
        _openChapter != chapter.id &&
        closing.localToGlobal(Offset.zero).dy <
            tapped.localToGlobal(Offset.zero).dy) {
      // The tapped row stays under the finger when a chapter above it closes.
      _scroll.jumpTo(math.max(0, _scroll.offset - closing.size.height));
    }
    setState(() {
      _openChapter = _openChapter == chapter.id ? null : chapter.id;
    });
    _revealOpenChapter();
  }

  /// Scrolls just enough to show the open chapter, at least from its title.
  void _revealOpenChapter() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? row = mounted ? _boxOf(_rows[_openChapter]) : null;
      if (row == null || !_scroll.hasClients) {
        return;
      }
      final RenderAbstractViewport viewport = RenderAbstractViewport.of(row);
      final double top =
          viewport.getOffsetToReveal(row, 0).offset -
          glassTopInset(context) -
          8;
      final double bottom =
          viewport.getOffsetToReveal(row, 1).offset + _tabBarSpace;
      final double target = math
          .min(math.max(_scroll.offset, bottom), top)
          .clamp(0, _scroll.position.maxScrollExtent);
      if ((target - _scroll.offset).abs() > 1) {
        unawaited(
          _scroll.animateTo(
            target,
            duration: _revealTime,
            curve: Curves.easeOutCubic,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<PlanOutlineChapter> chapters = widget.outline.chapters;
    final List<PlanOutlineChapter> listed = <PlanOutlineChapter>[
      for (final PlanOutlineChapter chapter in chapters)
        if (chapters.length == 1 ||
            chapter.group > 0 ||
            chapter.hasNumberedParts ||
            chapter.words >= _coverWords)
          chapter,
    ];
    bool quickStart(PlanOutlineChapter chapter) {
      final int? number = int.tryParse(chapter.number);
      return number != null && number <= widget.quickStartChapters;
    }

    final List<PlanOutlineChapter> numbered = <PlanOutlineChapter>[
      for (final PlanOutlineChapter chapter in listed)
        if (!chapter.isAppendix) chapter,
    ];
    final bool split = widget.quickStartChapters > 0;
    final List<(String, List<PlanOutlineChapter>)> groups =
        <(String, List<PlanOutlineChapter>)>[
          if (split) ...<(String, List<PlanOutlineChapter>)>[
            (l10n.programGroupQuickStart, numbered.where(quickStart).toList()),
            (
              l10n.programGroupMethod,
              numbered
                  .where((PlanOutlineChapter chapter) => !quickStart(chapter))
                  .toList(),
            ),
          ] else
            (l10n.programGroupChapters, numbered),
          (
            l10n.programGroupAppendices,
            listed
                .where((PlanOutlineChapter chapter) => chapter.isAppendix)
                .toList(),
          ),
        ];

    final PlanOutlinePart? next = widget.outline.partById(
      widget.reading.nextUnread(<String>[
        for (final PlanOutlineChapter chapter in listed)
          for (final PlanOutlinePart part in chapter.parts) part.id,
      ]),
    );
    return SingleChildScrollView(
      controller: _scroll,
      padding: glassContentPadding(
        context,
        const EdgeInsets.fromLTRB(16, 16, 16, _tabBarSpace),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (next != null)
            _ContinueReading(
              label: widget.reading.partId == null
                  ? l10n.programStartReading
                  : l10n.programContinueReading,
              part: next.label,
              onTap: () => widget.onOpenPart(
                next,
                next.id == widget.reading.partId ? widget.reading.partPage : 0,
              ),
            ),
          for (final (String title, List<PlanOutlineChapter> items) in groups)
            if (items.isNotEmpty) ...<Widget>[
              const SizedBox(height: 18),
              _GroupHeader(
                title: title,
                minutes: items.fold(
                  0,
                  (int sum, PlanOutlineChapter chapter) =>
                      sum + _chapterMinutes(chapter),
                ),
              ),
              const SizedBox(height: 8),
              _GroupCard(
                children: <Widget>[
                  for (final PlanOutlineChapter chapter in items)
                    _ChapterRow(
                      key: _rows.putIfAbsent(chapter.id, GlobalKey.new),
                      chapter: chapter,
                      read: widget.reading.read,
                      open: _openChapter == chapter.id,
                      partsKey: _openParts,
                      onTap: chapter.hasNumberedParts
                          ? () => _toggle(chapter)
                          : () => widget.onOpenPart(chapter.parts.single, 0),
                      onOpenPart: widget.onOpenPart,
                    ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

int _chapterMinutes(PlanOutlineChapter chapter) {
  return math.max(1, (chapter.words / _wordsPerMinute).round());
}

/// Green that stays readable as small text on a white card.
Color _readColor(AppPalette palette) {
  return palette.brightness == Brightness.dark
      ? palette.live
      : const Color(0xFF15803D);
}

TextStyle _text(double size, double line, int weight, Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: size,
    height: line / size,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: <FontVariation>[FontVariation('wght', weight.toDouble())],
    color: color,
  );
}

class _ContinueReading extends StatelessWidget {
  const _ContinueReading({
    required this.label,
    required this.part,
    required this.onTap,
  });

  final String label;
  final String part;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Semantics(
      button: true,
      child: Material(
        color: palette.amber,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(label, style: _text(13, 18, 700, palette.onAmber)),
                      const SizedBox(height: 2),
                      Text(part, style: _text(17, 22, 700, palette.onAmber)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.chevron_right, color: palette.onAmber),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title, required this.minutes});

  final String title;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final Color color = AppPalette.of(context).onSurfaceVariant;
    return Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: _text(13, 18, 700, color)),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          context.l10n.programMinutes(minutes),
          style: _text(13, 18, 600, color),
        ),
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.surfaceHighest),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) Divider(color: palette.surfaceHighest),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.chapter,
    required this.read,
    required this.open,
    required this.partsKey,
    required this.onTap,
    required this.onOpenPart,
    super.key,
  });

  final PlanOutlineChapter chapter;
  final Set<String> read;
  final bool open;

  /// Marks the list of parts of the open chapter.
  final Key partsKey;
  final VoidCallback onTap;
  final OpenProgramPart onOpenPart;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final int total = chapter.parts.length;
    final int done = chapter.parts
        .where((PlanOutlinePart part) => read.contains(part.id))
        .length;
    final String minutes = l10n.programMinutes(_chapterMinutes(chapter));
    final String info = done == total
        ? l10n.programPartRead
        : done > 0
        ? '${l10n.programPartsRead(done, total)} · $minutes'
        : chapter.hasNumberedParts
        ? '${l10n.homePlanParts(total)} · $minutes'
        : minutes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          button: true,
          expanded: chapter.hasNumberedParts ? open : null,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Row(
                children: <Widget>[
                  _ChapterMark(chapter: chapter),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          chapter.title,
                          style: _text(15, 20, 600, palette.onSurface),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          info,
                          style: _text(
                            12,
                            16,
                            600,
                            done == total
                                ? _readColor(palette)
                                : palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (chapter.hasNumberedParts)
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.expand_more,
                        color: palette.onSurfaceVariant,
                      ),
                    )
                  else
                    Icon(Icons.chevron_right, color: palette.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
        if (open)
          Padding(
            key: partsKey,
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final PlanOutlinePart part in chapter.parts)
                  _PartRow(
                    part: part,
                    read: read.contains(part.id),
                    onTap: () => onOpenPart(part, 0),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Number of the chapter on its color, the same as on the rail of the reader.
class _ChapterMark extends StatelessWidget {
  const _ChapterMark({required this.chapter});

  static const double _size = 40;

  /// Chapter colors at least this light carry dark numbers.
  static const double _lightLuminance = 0.24;

  final PlanOutlineChapter chapter;

  @override
  Widget build(BuildContext context) {
    final Color color = PlanChapterColors.forGroup(chapter.group);
    final Color ink = color.computeLuminance() >= _lightLuminance
        ? const Color(0xFF14110C)
        : Colors.white;
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: chapter.hasNumberedParts
          ? Text(
              chapter.number,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 20,
                height: 1.2,
                fontWeight: FontWeight.w600,
                fontVariations: const <FontVariation>[
                  FontVariation('wght', 600),
                ],
                color: ink,
              ),
            )
          : Icon(Icons.menu_book, size: 22, color: ink),
    );
  }
}

class _PartRow extends StatelessWidget {
  const _PartRow({required this.part, required this.read, required this.onTap});

  final PlanOutlinePart part;
  final bool read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final int minutes = (part.words / _wordsPerMinute).round();
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Divider(color: palette.surfaceHighest),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: <Widget>[
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 32),
                        child: Text(
                          part.number,
                          style: _text(13, 18, 700, palette.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          part.title,
                          style: _text(14, 19, 400, palette.onSurface),
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (read)
                        Icon(
                          Icons.check,
                          size: 20,
                          color: _readColor(palette),
                          semanticLabel: l10n.programPartRead,
                        )
                      else
                        Text(
                          minutes < 1
                              ? l10n.programUnderMinute
                              : l10n.programMinutes(minutes),
                          style: _text(12, 16, 600, palette.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
