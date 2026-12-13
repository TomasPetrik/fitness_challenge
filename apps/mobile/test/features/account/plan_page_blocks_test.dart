import 'package:fch_plan_reader/fch_plan_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('removes duplicate chapter h2', () {
    final List<TrainingPlanBlock> blocks = planBlocksWithoutDuplicateChapterTitle(
      <TrainingPlanBlock>[
        const TrainingPlanBlock(type: 'heading', level: 2, text: 'Tréningy'),
        const TrainingPlanBlock(type: 'paragraph', text: 'Text'),
      ],
      'Tréningy',
    );
    expect(blocks, hasLength(1));
    expect(blocks.single.type, 'paragraph');
  });
}