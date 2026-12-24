import 'package:fch_design/fch_design.dart';
import 'package:fch_plan_reader/fch_plan_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

TrainingPlanDocument _tallTablePlan() {
  return TrainingPlanDocument(
    title: 'Test',
    license: 'Licencované',
    chapters: const <TrainingPlanChapter>[
      TrainingPlanChapter(
        id: 'intro',
        title: 'Piliere',
        group: 0,
        startPage: 0,
        pageCount: 1,
      ),
    ],
    pages: <TrainingPlanPage>[
      TrainingPlanPage(
        blocks: <TrainingPlanBlock>[
          const TrainingPlanBlock(
            type: 'paragraph',
            text: 'Úvodný text o pilieroch.',
          ),
          TrainingPlanBlock(
            type: 'table',
            columns: const <String>['Pilier', 'Čím sa rozvíja'],
            rows: List<List<String>>.generate(
              12,
              (int i) => <String>['Pilier $i', 'Popis tréningu $i'],
            ),
          ),
        ],
      ),
    ],
  );
}

void main() {
  testWidgets('paged reader scrolls tall pages without overflow', (
    WidgetTester tester,
  ) async {
  final List<FlutterErrorDetails> errors = <FlutterErrorDetails>[];
  final FlutterExceptionHandler? oldHandler = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    errors.add(details);
    oldHandler?.call(details);
  };
  addTearDown(() => FlutterError.onError = oldHandler);

  await tester.binding.setSurfaceSize(const Size(360, 520));
  addTearDown(() async => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: SizedBox(
        height: 520,
        width: 360,
        child: TrainingPlanReader(document: _tallTablePlan()),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final bool overflow = errors.any(
    (FlutterErrorDetails e) =>
        e.exceptionAsString().contains('overflowed'),
  );
  expect(overflow, isFalse);

  expect(find.byType(SingleChildScrollView), findsOneWidget);
  await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -240));
  await tester.pumpAndSettle();
  expect(
    errors.any(
      (FlutterErrorDetails e) =>
          e.exceptionAsString().contains('overflowed'),
    ),
    isFalse,
  );
  });

  testWidgets('wide table scrolls sideways and keeps the page', (
    WidgetTester tester,
  ) async {
    await _pumpReader(
      tester,
      _pages(<List<TrainingPlanBlock>>[
        <TrainingPlanBlock>[
          TrainingPlanBlock(
            type: 'table',
            columns: List<String>.generate(6, (int i) => 'Stĺpec číslo $i'),
            rows: <List<String>>[
              List<String>.generate(6, (int i) => 'Hodnota $i'),
            ],
          ),
        ],
        const <TrainingPlanBlock>[],
      ]),
    );
    final double before = tester.getTopLeft(find.text('Hodnota 5')).dx;
    expect(before, greaterThan(360));

    await tester.drag(find.byType(PlanTable), const Offset(-3000, 0));
    await tester.pumpAndSettle();

    expect(tester.getTopRight(find.text('Hodnota 5')).dx, lessThan(360));
    expect(find.text('1 / 2'), findsOneWidget);
  });

  testWidgets('source label lists its pages and opens one', (
    WidgetTester tester,
  ) async {
    final List<Uri> opened = <Uri>[];
    final Uri url = Uri.parse('https://example.com/study');
    await _pumpReader(
      tester,
      _pages(<List<TrainingPlanBlock>>[
        <TrainingPlanBlock>[
          TrainingPlanBlock(
            type: 'list',
            entries: <TrainingPlanListEntry>[
              TrainingPlanListEntry(
                marker: '1.',
                parts: <TrainingPlanInlinePart>[
                  const TrainingPlanInlinePart(type: 'strong', text: 'Sila'),
                  TrainingPlanInlinePart(
                    type: 'source',
                    text: 'zdroj',
                    links: <TrainingPlanLink>[
                      TrainingPlanLink(text: 'Štúdia', url: url),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ]),
      onOpenLink: opened.add,
    );
    expect(find.text('1.'), findsOneWidget);
    expect(find.textContaining('Sila', findRichText: true), findsOneWidget);

    await tester.tap(find.text('zdroj'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Štúdia'));
    expect(opened, <Uri>[url]);
  });

  testWidgets('the end of a long page leads to the next one', (
    WidgetTester tester,
  ) async {
    await _pumpReader(
      tester,
      _pages(<List<TrainingPlanBlock>>[
        <TrainingPlanBlock>[
          for (var i = 0; i < 30; i++)
            TrainingPlanBlock(type: 'paragraph', text: 'Odsek $i'),
        ],
        const <TrainingPlanBlock>[
          TrainingPlanBlock(type: 'heading', level: 3, text: '1.2 Ďalej'),
        ],
      ]),
    );
    final Finder next = find.widgetWithText(OutlinedButton, '1.2 Ďalej');
    await tester.scrollUntilVisible(
      next,
      300,
      scrollable: find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    // Dragging past the top returns. Past the bottom only a new drag goes on.
    await tester.drag(find.byType(PageView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.drag(find.text('Odsek 3'), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.drag(find.text('Odsek 29'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
  });
}

TrainingPlanDocument _pages(List<List<TrainingPlanBlock>> pages) {
  return TrainingPlanDocument(
    title: 'Test',
    license: '',
    chapters: <TrainingPlanChapter>[
      TrainingPlanChapter(
        id: 'one',
        title: 'Kapitola',
        group: 0,
        startPage: 0,
        pageCount: pages.length,
      ),
    ],
    pages: <TrainingPlanPage>[
      for (final List<TrainingPlanBlock> blocks in pages)
        TrainingPlanPage(blocks: blocks),
    ],
  );
}

Future<void> _pumpReader(
  WidgetTester tester,
  TrainingPlanDocument document, {
  ValueChanged<Uri>? onOpenLink,
}) async {
  await tester.binding.setSurfaceSize(const Size(360, 640));
  addTearDown(() async => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: TrainingPlanReader(document: document, onOpenLink: onOpenLink),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
