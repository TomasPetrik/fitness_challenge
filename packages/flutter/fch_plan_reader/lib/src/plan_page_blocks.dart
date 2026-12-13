import 'package:fch_plan_reader/src/training_plan.dart';

String normalizePlanHeading(String value) {
  return value
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(' · pokračovanie', '')
      .trim();
}

/// Drops the first h1/h2 that duplicates the sticky chapter title.
List<TrainingPlanBlock> planBlocksWithoutDuplicateChapterTitle(
  List<TrainingPlanBlock> blocks,
  String chapterTitle,
) {
  if (chapterTitle.trim().isEmpty) {
    return blocks;
  }
  final String needle = normalizePlanHeading(chapterTitle);
  var removed = false;
  final List<TrainingPlanBlock> out = <TrainingPlanBlock>[];
  for (final TrainingPlanBlock block in blocks) {
    if (!removed &&
        block.type == 'heading' &&
        block.level <= 2 &&
        normalizePlanHeading(block.text) == needle) {
      removed = true;
      continue;
    }
    out.add(block);
  }
  return out;
}