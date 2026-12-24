import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/training_program/presentation/calculator_chapter.dart';
import 'package:flutter_test/flutter_test.dart';

TrainingPlanBlock _heading(String text) {
  return TrainingPlanBlock(type: 'heading', level: 3, text: text);
}

TrainingPlanDocument _plan(List<List<String>> pages) {
  return TrainingPlanDocument(
    title: 'Plán',
    license: '',
    chapters: const <TrainingPlanChapter>[
      TrainingPlanChapter(
        id: 'plan',
        title: '3. Plán',
        group: 3,
        startPage: 1,
        pageCount: 4,
      ),
      TrainingPlanChapter(
        id: 'next',
        title: '4. Disciplína',
        group: 1,
        startPage: 5,
        pageCount: 1,
      ),
    ],
    pages: <TrainingPlanPage>[
      for (final List<String> headings in pages)
        TrainingPlanPage(blocks: headings.map(_heading).toList()),
    ],
  );
}

void main() {
  test('a link replaces chapter 3.1 that takes several pages', () {
    final TrainingPlanDocument linked = linkCalculatorChapter(
      _plan(const <List<String>>[
        <String>['1.1 Úvod'],
        <String>['3. Plán', '3.1 Zostav si plán', 'Tvoj štart'],
        <String>['3.1.2 EMOM'],
        <String>['3.1.4 SpeedFIT', '3.2 Charakteristika'],
        <String>['3.3 Tvorba'],
        <String>['4.1 Disciplína'],
      ]),
      linkText: 'Kalkulačka',
    );

    expect(
      linked.pages.map(
        (TrainingPlanPage page) =>
            page.blocks.map((TrainingPlanBlock block) => block.text).toList(),
      ),
      <List<String>>[
        <String>['1.1 Úvod'],
        <String>[
          '3. Plán',
          '3.1 Zostav si plán',
          'Kalkulačka',
          '3.2 Charakteristika',
        ],
        <String>['3.3 Tvorba'],
        <String>['4.1 Disciplína'],
      ],
    );
    expect(
      linked.chapters.map(
        (TrainingPlanChapter chapter) => (chapter.startPage, chapter.pageCount),
      ),
      <(int, int)>[(1, 2), (3, 1)],
    );
  });

  test('a plan without chapter 3.2 stays as it is', () {
    final TrainingPlanDocument plan = _plan(const <List<String>>[
      <String>['3.1 Zostav si plán'],
    ]);
    expect(linkCalculatorChapter(plan, linkText: 'x'), same(plan));
  });
}
