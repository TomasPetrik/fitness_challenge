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
}