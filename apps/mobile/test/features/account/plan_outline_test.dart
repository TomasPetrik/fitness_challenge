import 'package:fch_design/fch_design.dart';
import 'package:fch_plan_reader/fch_plan_reader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

TrainingPlanBlock _part(String text) {
  return TrainingPlanBlock(type: 'heading', level: 3, text: text);
}

TrainingPlanBlock _text(int words) {
  return TrainingPlanBlock(
    type: 'paragraph',
    text: List<String>.filled(words, 'slovo').join(' '),
  );
}

/// 2.1 and 2.2 share a page, 2.2 goes on over the next one, and A.1 follows.
TrainingPlanDocument _document() {
  return TrainingPlanDocument(
    title: 'Program',
    license: '',
    chapters: const <TrainingPlanChapter>[
      TrainingPlanChapter(
        id: 'cover',
        title: 'Program',
        group: 0,
        startPage: 0,
        pageCount: 1,
      ),
      TrainingPlanChapter(
        id: 'tests',
        title: '2. Vstupné testovanie',
        group: 1,
        startPage: 1,
        pageCount: 2,
      ),
      TrainingPlanChapter(
        id: 'tables',
        title: 'Príloha A – Tabuľky',
        group: 2,
        startPage: 3,
        pageCount: 1,
      ),
    ],
    pages: <TrainingPlanPage>[
      TrainingPlanPage(blocks: <TrainingPlanBlock>[_text(5)]),
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[
          const TrainingPlanBlock(
            type: 'heading',
            level: 2,
            text: '2. Vstupné testovanie',
          ),
          _part('2.1 Účel'),
          _text(40),
          _part('2.2 Testy'),
          for (var i = 0; i < 6; i++) _text(150),
        ],
      ),
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[
          const TrainingPlanBlock(
            type: 'heading',
            level: 4,
            text: '2.2.1 Sila',
          ),
          _text(20),
        ],
      ),
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[_part('A.1 Hodnoty'), _text(10)],
      ),
    ],
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required String partId,
  required List<String> read,
  List<String>? places,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final TrainingPlanDocument document = _document();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: TrainingPlanReader(
          document: document,
          initialPart: PlanOutline.of(document).partById(partId),
          onPartsRead: (List<PlanOutlinePart> parts) =>
              read.addAll(parts.map((PlanOutlinePart part) => part.number)),
          onPlaceChanged: (PlanOutlinePart part, int page) =>
              places?.add('${part.number}+$page'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('the outline finds parts, their pages, and their length', () {
    final PlanOutline outline = PlanOutline.of(_document());
    expect(outline.parts.map((PlanOutlinePart part) => part.id), <String>[
      'cover',
      'tests/2.1',
      'tests/2.2',
      'tables/A.1',
    ]);
    final PlanOutlineChapter tests = outline.chapters[1];
    expect(tests.number, '2');
    expect(tests.title, 'Vstupné testovanie');
    expect(tests.isAppendix, isFalse);
    expect(tests.parts.first.title, 'Účel');
    expect(tests.parts.first.headingIndex, isNull);
    // The heading counts with its number, and so does the chapter title.
    expect(tests.parts.first.words, 3 + 2 + 40);
    expect(tests.parts.last.headingIndex, 3);
    expect(tests.parts.last.startPage, 1);
    expect(tests.parts.last.lastPage, 2);
    expect(outline.chapters.last.title, 'Tabuľky');
    expect(outline.chapters.last.isAppendix, isTrue);
    expect(outline.chapters.first.hasNumberedParts, isFalse);
  });

  testWidgets('a part in the middle of a page opens at its heading', (
    WidgetTester tester,
  ) async {
    final List<String> read = <String>[];
    final List<String> places = <String>[];
    await _pump(tester, partId: 'tests/2.2', read: read, places: places);
    final double top = tester.getTopLeft(find.text('2.2 Testy')).dy;
    expect(top, inInclusiveRange(56, 90));

    // The part above was skipped, and this one goes on over the page.
    await tester.pump(const Duration(seconds: 4));
    final Finder next = find.widgetWithText(OutlinedButton, '2.2.1 Sila');
    await tester.dragUntilVisible(
      next,
      find.byType(PageView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(read, isEmpty);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(places, <String>['2.2+1']);
    expect(read, isEmpty);
    await tester.pump(const Duration(seconds: 4));
    expect(read, <String>['2.2']);
  });

  testWidgets('scrolling past the end of a part reads it', (
    WidgetTester tester,
  ) async {
    final List<String> read = <String>[];
    await _pump(tester, partId: 'tests/2.1', read: read);
    expect(read, isEmpty);
    await tester.drag(find.byType(PageView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(read.toSet(), <String>{'2.1'});
  });

  testWidgets('jumping over pages reads nothing', (WidgetTester tester) async {
    final List<String> read = <String>[];
    final List<String> places = <String>[];
    await _pump(tester, partId: 'tests/2.1', read: read, places: places);
    await tester.tapAt(const Offset(355, 630));
    await tester.pumpAndSettle();
    expect(find.text('4 / 4'), findsOneWidget);
    expect(places, <String>['A.1+0']);
    expect(read, isEmpty);
  });
}
