import 'package:fitness_challenge/features/account/domain/training_plan.dart';

final RegExp _calculatorHeading = RegExp(r'^3\.1\s');
final RegExp _nextHeading = RegExp(r'^3\.2\s');

/// Chapter 3.1 arrives from the server without its form and tables. The rest
/// of its text describes them, so a link to the native calculator replaces
/// everything between its heading and chapter 3.2.
///
/// The plan stays as it is when both headings are not on one page.
TrainingPlanDocument linkCalculatorChapter(
  TrainingPlanDocument document, {
  required String linkText,
}) {
  for (var page = 0; page < document.pages.length; page++) {
    final List<TrainingPlanBlock> blocks = document.pages[page].blocks;
    final int start = _headingIndex(blocks, _calculatorHeading);
    final int end = _headingIndex(blocks, _nextHeading);
    if (start < 0 || end < start) {
      continue;
    }
    return TrainingPlanDocument(
      title: document.title,
      license: document.license,
      chapters: document.chapters,
      pages: <TrainingPlanPage>[
        ...document.pages.take(page),
        TrainingPlanPage(
          blocks: <TrainingPlanBlock>[
            ...blocks.take(start + 1),
            TrainingPlanBlock(
              type: TrainingPlanBlock.leadingPageLinkType,
              text: linkText,
            ),
            ...blocks.skip(end),
          ],
        ),
        ...document.pages.skip(page + 1),
      ],
    );
  }
  return document;
}

int _headingIndex(List<TrainingPlanBlock> blocks, RegExp title) {
  return blocks.indexWhere(
    (TrainingPlanBlock block) =>
        block.type == 'heading' && title.hasMatch(block.text.trimLeft()),
  );
}
