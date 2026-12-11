import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/presentation/plan_page_blocks.dart';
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