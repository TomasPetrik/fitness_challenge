import 'package:fitness_challenge/features/account/domain/training_plan.dart';

final RegExp _calculatorHeading = RegExp(r'^3\.1\s');
final RegExp _nextHeading = RegExp(r'^3\.2\s');

/// Chapter 3.1 arrives from the server without its form and tables. The rest
/// of its text describes them, so a link to the native calculator replaces
/// everything between its heading and chapter 3.2, also over several pages.
///
/// The plan stays as it is when it lacks one of the headings.
TrainingPlanDocument linkCalculatorChapter(
  TrainingPlanDocument document, {
  required String linkText,
}) {
  final (int, int)? start = _findHeading(document, _calculatorHeading);
  final (int, int)? end = _findHeading(document, _nextHeading);
  if (start == null || end == null) {
    return document;
  }
  final (int startPage, int startBlock) = start;
  final (int endPage, int endBlock) = end;
  if (endPage < startPage || endPage == startPage && endBlock < startBlock) {
    return document;
  }
  int movedPage(int page) {
    return page <= startPage
        ? page
        : page <= endPage
        ? startPage
        : page - (endPage - startPage);
  }

  return TrainingPlanDocument(
    title: document.title,
    license: document.license,
    chapters: <TrainingPlanChapter>[
      for (final TrainingPlanChapter chapter in document.chapters)
        TrainingPlanChapter(
          id: chapter.id,
          title: chapter.title,
          group: chapter.group,
          startPage: movedPage(chapter.startPage),
          pageCount:
              movedPage(chapter.startPage + chapter.pageCount) -
              movedPage(chapter.startPage),
        ),
    ],
    pages: <TrainingPlanPage>[
      ...document.pages.take(startPage),
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[
          ...document.pages[startPage].blocks.take(startBlock + 1),
          TrainingPlanBlock(
            type: TrainingPlanBlock.leadingPageLinkType,
            text: linkText,
          ),
          ...document.pages[endPage].blocks.skip(endBlock),
        ],
      ),
      ...document.pages.skip(endPage + 1),
    ],
  );
}

/// Page and block of the first heading with [title].
(int, int)? _findHeading(TrainingPlanDocument document, RegExp title) {
  for (final (int page, TrainingPlanPage content) in document.pages.indexed) {
    final int block = content.blocks.indexWhere(
      (TrainingPlanBlock block) =>
          block.type == 'heading' && title.hasMatch(block.text.trimLeft()),
    );
    if (block >= 0) {
      return (page, block);
    }
  }
  return null;
}
