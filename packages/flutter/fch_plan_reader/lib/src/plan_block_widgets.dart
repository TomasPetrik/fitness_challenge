import 'dart:async';

import 'package:fch_design/fch_design.dart';
import 'package:fch_plan_reader/src/training_plan.dart';
import 'package:flutter/material.dart';

const Color _changeColor = Color(0x4522C55E);

class PlanPageBody extends StatelessWidget {
  const PlanPageBody({
    required this.blocks,
    required this.palette,
    this.onLeadingPageLink,
    this.onOpenLink,
    super.key,
  });

  final List<TrainingPlanBlock> blocks;
  final AppPalette palette;

  /// Opens the leading page. Null hides the blocks that link to it.
  final VoidCallback? onLeadingPageLink;

  /// Opens a web page. Null shows links and sources as text.
  final ValueChanged<Uri>? onOpenLink;

  /// A heading stands apart from the text above and close to its own.
  double _gapBefore(int index) {
    if (blocks[index].type == 'heading') {
      return blocks[index - 1].type == 'heading' ? 14 : 28;
    }
    return blocks[index - 1].type == 'heading' ? 10 : 14;
  }

  @override
  Widget build(BuildContext context) {
    if (blocks.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < blocks.length; i++) ...<Widget>[
          if (i > 0) SizedBox(height: _gapBefore(i)),
          PlanBlockWidget(
            block: blocks[i],
            palette: palette,
            onLeadingPageLink: onLeadingPageLink,
            onOpenLink: onOpenLink,
          ),
        ],
      ],
    );
  }
}

class PlanBlockWidget extends StatelessWidget {
  const PlanBlockWidget({
    required this.block,
    required this.palette,
    this.onLeadingPageLink,
    this.onOpenLink,
    super.key,
  });

  final TrainingPlanBlock block;
  final AppPalette palette;
  final VoidCallback? onLeadingPageLink;
  final ValueChanged<Uri>? onOpenLink;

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
        return Semantics(
          header: true,
          child: Text(
            block.text,
            style: _headingStyle(
              text,
              block.level,
            )?.copyWith(backgroundColor: block.highlight ? _changeColor : null),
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
        return PlanRichText(
          parts: _parts,
          palette: palette,
          onOpenLink: onOpenLink,
        );
      case 'list':
        return _PlanList(
          entries: block.entries,
          palette: palette,
          onOpenLink: onOpenLink,
        );
      case 'figure':
        return _PlanFigure(block: block, palette: palette);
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
        return PlanRichText(
          parts: _parts,
          palette: palette,
          onOpenLink: onOpenLink,
        );
    }
  }

  List<TrainingPlanInlinePart> get _parts {
    if (block.parts.isNotEmpty) {
      return block.parts;
    }
    return <TrainingPlanInlinePart>[
      TrainingPlanInlinePart(
        type: block.highlight ? 'change' : 'text',
        text: block.text,
      ),
    ];
  }

  /// 1 plan, 2 chapter, 3 its part (3.1), 4 a smaller part (3.1.1), 5 a
  /// heading without a number.
  TextStyle? _headingStyle(TextTheme text, int level) {
    switch (level) {
      case 1:
        return text.headlineMedium;
      case 2:
        return text.headlineSmall;
      case 3:
        return text.titleLarge?.copyWith(fontSize: 20, color: palette.gold);
      case 4:
        return text.titleMedium?.copyWith(fontSize: 17);
      default:
        return text.titleSmall?.copyWith(fontSize: 15, letterSpacing: 0.2);
    }
  }
}

/// Paragraph with bold runs, chips, links, and source labels in one flow.
class PlanRichText extends StatelessWidget {
  const PlanRichText({
    required this.parts,
    required this.palette,
    this.onOpenLink,
    super.key,
  });

  final List<TrainingPlanInlinePart> parts;
  final AppPalette palette;
  final ValueChanged<Uri>? onOpenLink;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          for (final TrainingPlanInlinePart part in parts) _span(part),
        ],
      ),
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: palette.onSurface, height: 1.55),
    );
  }

  InlineSpan _span(TrainingPlanInlinePart part) {
    final ValueChanged<Uri>? onOpen = onOpenLink;
    switch (part.type) {
      case 'strong':
        return TextSpan(text: part.text, style: _planBold);
      case 'change':
        return TextSpan(
          text: part.text,
          style: const TextStyle(backgroundColor: _changeColor),
        );
      case 'chip':
        return _inline(PlanAppChip(label: part.text, palette: palette));
      case 'source' when part.links.isNotEmpty:
        return _inline(
          _SourceLabel(part: part, palette: palette, onOpenLink: onOpen),
        );
      case 'link' when onOpen != null && part.links.isNotEmpty:
        return _inline(
          Semantics(
            link: true,
            child: InkWell(
              onTap: () => onOpen(part.links.first.url),
              child: Text(
                part.text,
                style: TextStyle(
                  color: palette.gold,
                  decoration: TextDecoration.underline,
                  decorationColor: palette.gold,
                ),
              ),
            ),
          ),
        );
      default:
        return TextSpan(text: part.text);
    }
  }

  InlineSpan _inline(Widget child) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: child,
      ),
    );
  }
}

/// The variable font needs the weight in both places.
const TextStyle _planBold = TextStyle(
  fontWeight: FontWeight.w700,
  fontVariations: <FontVariation>[FontVariation('wght', 700)],
);

/// Yellow label that lists the sources of a paragraph.
class _SourceLabel extends StatelessWidget {
  const _SourceLabel({
    required this.part,
    required this.palette,
    required this.onOpenLink,
  });

  final TrainingPlanInlinePart part;
  final AppPalette palette;
  final ValueChanged<Uri>? onOpenLink;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => unawaited(_showSources(context)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: palette.amber.withValues(alpha: 0.6)),
          ),
          child: Text(
            part.text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: palette.gold,
              height: 1.1,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showSources(BuildContext context) {
    final ValueChanged<Uri>? onOpen = onOpenLink;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: palette.surfaceHigh,
      builder: (BuildContext context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            for (final TrainingPlanLink link in part.links)
              ListTile(
                title: Text(
                  link.text,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                subtitle: Text(link.url.host),
                trailing: onOpen == null
                    ? null
                    : Icon(Icons.open_in_new, size: 18, color: palette.gold),
                onTap: onOpen == null ? null : () => onOpen(link.url),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlanList extends StatelessWidget {
  const _PlanList({
    required this.entries,
    required this.palette,
    required this.onOpenLink,
  });

  static const double _markerWidth = 24;

  final List<TrainingPlanListEntry> entries;
  final AppPalette palette;
  final ValueChanged<Uri>? onOpenLink;

  @override
  Widget build(BuildContext context) {
    final TextStyle? markerStyle = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: palette.gold, height: 1.55)
        .merge(_planBold);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: <Widget>[
        for (final TrainingPlanListEntry entry in entries)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: _markerWidth),
                child: Text(entry.marker, style: markerStyle),
              ),
              Expanded(
                child: PlanRichText(
                  parts: entry.parts,
                  palette: palette,
                  onOpenLink: onOpenLink,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Phases of an exercise side by side with a caption.
class _PlanFigure extends StatelessWidget {
  const _PlanFigure({required this.block, required this.palette});

  static const double _phoneVideoRatio = 9 / 16;

  final TrainingPlanBlock block;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: <Widget>[
        Row(
          spacing: 6,
          children: <Widget>[
            for (final TrainingPlanImage image in block.images)
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: _phoneVideoRatio,
                    child: ColoredBox(
                      color: palette.surfaceLow,
                      child: Image.network(
                        image.url,
                        fit: BoxFit.cover,
                        semanticLabel: image.alt,
                        // Offline the plan stays readable without pictures.
                        errorBuilder: (_, _, _) => Icon(
                          Icons.image_not_supported_outlined,
                          color: palette.onSurfaceVariant,
                          semanticLabel: image.alt,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (block.text.isNotEmpty)
          Text(block.text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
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
    final TextTheme text = Theme.of(context).textTheme;
    final bool night = palette.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: hudCardDecoration(accent: palette.amber, night: night),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: <Widget>[
            if (block.title.isNotEmpty)
              Text(
                block.title,
                style: text.titleSmall?.copyWith(
                  fontFamily: AppFonts.display,
                  color: palette.onSurface,
                ),
              ),
            for (final String item in block.items)
              Text(
                item,
                style: text.bodyMedium?.copyWith(
                  color: palette.onSurface,
                  height: 1.5,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Table of the plan. Two columns fit the phone, more of them scroll sideways
/// like the tables of the calculator.
class PlanTable extends StatelessWidget {
  const PlanTable({required this.block, required this.palette, super.key});

  static const double _maximumCellWidth = 200;

  /// A column of short values, such as days, takes only the width it needs.
  static const int _shortCellLength = 12;

  final TrainingPlanBlock block;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final int columnCount = block.columns.isNotEmpty
        ? block.columns.length
        : (block.rows.isEmpty ? 0 : block.rows.first.length);
    if (columnCount == 0) {
      return const SizedBox.shrink();
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: palette.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: columnCount <= 2
            ? _table(context, <int, TableColumnWidth>{
                for (var i = 0; i < columnCount; i++)
                  i: _isShort(i) && !_isShort(columnCount - 1)
                      ? const IntrinsicColumnWidth()
                      : const FlexColumnWidth(),
              })
            : LayoutBuilder(
                builder: (BuildContext context, BoxConstraints box) =>
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: box.maxWidth),
                        child: _table(context, <int, TableColumnWidth>{
                          for (var i = 0; i < columnCount; i++)
                            i: const IntrinsicColumnWidth(flex: 1),
                        }, maximumCellWidth: _maximumCellWidth),
                      ),
                    ),
              ),
      ),
    );
  }

  bool _isShort(int column) {
    return <List<String>>[block.columns, ...block.rows].every(
      (List<String> row) =>
          column >= row.length || row[column].length <= _shortCellLength,
    );
  }

  Widget _table(
    BuildContext context,
    Map<int, TableColumnWidth> widths, {
    double maximumCellWidth = double.infinity,
  }) {
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle? header = text.labelMedium?.copyWith(
      color: palette.gold,
      letterSpacing: 0.3,
    );
    final TextStyle? cell = text.bodyMedium?.copyWith(
      fontSize: 14,
      color: palette.onSurface,
      height: 1.4,
    );
    TableRow row(List<String> values, TextStyle? first, TextStyle? others) {
      return TableRow(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: palette.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
        ),
        children: <Widget>[
          for (var i = 0; i < widths.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maximumCellWidth),
                child: Text(
                  i < values.length ? values[i] : '',
                  style: i == 0 ? first : others,
                ),
              ),
            ),
        ],
      );
    }

    return Table(
      columnWidths: widths,
      children: <TableRow>[
        if (block.columns.isNotEmpty) row(block.columns, header, header),
        for (final List<String> values in block.rows)
          row(values, cell?.merge(_planBold), cell),
      ],
    );
  }
}
