import 'package:fch_plan_reader/src/training_plan.dart';

/// Contents of a [TrainingPlanDocument]: its chapters and their numbered parts.
class PlanOutline {
  PlanOutline._(this.chapters)
    : parts = <PlanOutlinePart>[
        for (final PlanOutlineChapter chapter in chapters) ...chapter.parts,
      ];

  factory PlanOutline.of(TrainingPlanDocument document) {
    final List<PlanOutlineChapter> chapters = <PlanOutlineChapter>[];
    for (final TrainingPlanChapter chapter in document.chapters) {
      final int end = (chapter.startPage + chapter.pageCount).clamp(
        0,
        document.pages.length,
      );
      if (chapter.startPage < 0 || chapter.startPage >= end) {
        continue;
      }
      chapters.add(_outlineChapter(document, chapter, end));
    }
    return PlanOutline._(chapters);
  }

  final List<PlanOutlineChapter> chapters;

  /// Parts of every chapter in reading order.
  final List<PlanOutlinePart> parts;

  PlanOutlinePart? partById(String? id) {
    for (final PlanOutlinePart part in parts) {
      if (part.id == id) {
        return part;
      }
    }
    return null;
  }

  /// Parts with some of their text on [page].
  List<PlanOutlinePart> partsOnPage(int page) {
    return <PlanOutlinePart>[
      for (final PlanOutlinePart part in parts)
        if (part.startPage <= page && page <= part.lastPage) part,
    ];
  }
}

class PlanOutlineChapter {
  const PlanOutlineChapter({
    required this.id,
    required this.group,
    required this.number,
    required this.title,
    required this.parts,
  });

  final String id;

  /// Picks the color, see `PlanChapterColors.forGroup`.
  final int group;

  /// `3` or `A`. Empty when the chapter has no numbered parts.
  final String number;

  /// Title without the number.
  final String title;

  /// Never empty: a chapter without numbered parts is one part.
  final List<PlanOutlinePart> parts;

  /// Whether the chapter has parts of its own to list.
  bool get hasNumberedParts => number.isNotEmpty;

  /// Chapters marked with a letter are appendices.
  bool get isAppendix => hasNumberedParts && int.tryParse(number) == null;

  int get words {
    return parts.fold(0, (int sum, PlanOutlinePart part) => sum + part.words);
  }
}

class PlanOutlinePart {
  const PlanOutlinePart({
    required this.id,
    required this.number,
    required this.title,
    required this.startPage,
    required this.lastPage,
    required this.headingIndex,
    required this.words,
  });

  /// Stays the same while the chapter and the number stay the same.
  final String id;

  /// `3.2` or `A.1`. Empty for a chapter without numbered parts.
  final String number;
  final String title;
  final int startPage;
  final int lastPage;

  /// Heading among the blocks of [startPage]. Null when the part starts at the
  /// top of that page.
  final int? headingIndex;
  final int words;

  String get label => number.isEmpty ? title : '$number $title';
}

final RegExp _partHeading = RegExp(r'^((\d+|[A-Z])\.\d+)\.?\s+(\S.*)$');
final RegExp _spaces = RegExp(r'\s+');
const int _partHeadingLevel = 3;

PlanOutlineChapter _outlineChapter(
  TrainingPlanDocument document,
  TrainingPlanChapter chapter,
  int end,
) {
  final List<_PartDraft> drafts = <_PartDraft>[];
  var number = '';
  // Text above the first numbered heading belongs to the first part.
  var wordsAbove = 0;
  for (var page = chapter.startPage; page < end; page++) {
    final List<TrainingPlanBlock> blocks = document.pages[page].blocks;
    for (var index = 0; index < blocks.length; index++) {
      final TrainingPlanBlock block = blocks[index];
      final RegExpMatch? heading =
          block.type == 'heading' && block.level == _partHeadingLevel
          ? _partHeading.firstMatch(block.text.trim())
          : null;
      if (heading != null) {
        if (drafts.isEmpty) {
          number = heading[2]!;
        }
        drafts.add(
          _PartDraft(
            number: heading[1]!,
            title: heading[3]!,
            startPage: page,
            headingIndex: drafts.any((_PartDraft d) => d.lastPage == page)
                ? index
                : null,
            words: drafts.isEmpty ? wordsAbove : 0,
          ),
        );
      }
      if (drafts.isEmpty) {
        wordsAbove += _blockWords(block);
      } else {
        drafts.last
          ..words += _blockWords(block)
          ..lastPage = page;
      }
    }
  }
  final String title = _titleWithoutNumber(chapter.title, number);
  return PlanOutlineChapter(
    id: chapter.id,
    group: chapter.group,
    number: number,
    title: title,
    parts: <PlanOutlinePart>[
      if (drafts.isEmpty)
        PlanOutlinePart(
          id: chapter.id,
          number: '',
          title: title,
          startPage: chapter.startPage,
          lastPage: end - 1,
          headingIndex: null,
          words: wordsAbove,
        ),
      for (final _PartDraft draft in drafts)
        PlanOutlinePart(
          id: '${chapter.id}/${draft.number}',
          number: draft.number,
          title: draft.title,
          startPage: draft.startPage,
          lastPage: draft.lastPage,
          headingIndex: draft.headingIndex,
          words: draft.words,
        ),
    ],
  );
}

/// `3. Plán` and `Príloha A – Testy` say the number that is shown apart.
String _titleWithoutNumber(String title, String number) {
  if (number.isEmpty) {
    return title;
  }
  final String rest = title.replaceFirst(
    RegExp('^(?:\\S+\\s+)?$number(?:\\.\\s+|\\s*[–—:-]\\s*)'),
    '',
  );
  return rest.isEmpty ? title : rest;
}

int _blockWords(TrainingPlanBlock block) {
  var words = _words(block.title);
  if (block.parts.isEmpty) {
    words += _words(block.text);
  }
  for (final TrainingPlanInlinePart part in block.parts) {
    words += _words(part.text);
  }
  for (final TrainingPlanListEntry entry in block.entries) {
    for (final TrainingPlanInlinePart part in entry.parts) {
      words += _words(part.text);
    }
  }
  for (final String text in <String>[
    if (block.entries.isEmpty) ...block.items,
    ...block.columns,
    for (final List<String> row in block.rows) ...row,
  ]) {
    words += _words(text);
  }
  return words;
}

int _words(String text) {
  final String trimmed = text.trim();
  return trimmed.isEmpty ? 0 : trimmed.split(_spaces).length;
}

class _PartDraft {
  _PartDraft({
    required this.number,
    required this.title,
    required this.startPage,
    required this.headingIndex,
    required this.words,
  }) : lastPage = startPage;

  final String number;
  final String title;
  final int startPage;
  final int? headingIndex;
  int lastPage;
  int words;
}
