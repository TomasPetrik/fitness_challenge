import 'dart:math' as math;

import 'package:fch_design/fch_design.dart';
import 'package:fch_plan_reader/fch_plan_reader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Perceived difference of two colors (distance in OKLab).
double _difference(Color a, Color b) {
  final List<double> x = _oklab(a);
  final List<double> y = _oklab(b);
  return math.sqrt(
    <double>[
      for (int i = 0; i < 3; i++) math.pow(x[i] - y[i], 2).toDouble(),
    ].reduce((double sum, double part) => sum + part),
  );
}

List<double> _oklab(Color color) {
  double linear(double c) => c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double root(double v) => math.pow(v, 1 / 3).toDouble();
  final double r = linear(color.r);
  final double g = linear(color.g);
  final double b = linear(color.b);
  final double l = root(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final double m = root(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final double s = root(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return <double>[
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  ];
}

void main() {
  // Nine chapters and appendices A to F.
  const int chapterCount = 15;

  test('every chapter and appendix has a clearly different color', () {
    for (int a = 1; a <= chapterCount; a++) {
      for (int b = a + 1; b <= chapterCount; b++) {
        expect(
          _difference(
            PlanChapterColors.forGroup(a),
            PlanChapterColors.forGroup(b),
          ),
          greaterThan(0.1),
          reason: 'groups $a and $b look alike',
        );
      }
    }
  });

  testWidgets('the rail paints each chapter in its own color', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: TrainingPlanReader(
          document: TrainingPlanDocument(
            title: 'Program',
            license: '',
            chapters: <TrainingPlanChapter>[
              for (int i = 0; i <= chapterCount; i++)
                TrainingPlanChapter(
                  id: '$i',
                  title: 'Kapitola $i',
                  group: i,
                  startPage: i,
                  pageCount: 1,
                ),
            ],
            pages: <TrainingPlanPage>[
              for (int i = 0; i <= chapterCount; i++)
                TrainingPlanPage(
                  blocks: <TrainingPlanBlock>[
                    TrainingPlanBlock(type: 'paragraph', text: 'Strana $i'),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    PaintPattern rail = paints..rect(color: Colors.white);
    for (int i = 1; i <= chapterCount; i++) {
      rail = rail..rect(color: PlanChapterColors.forGroup(i));
    }
    expect(
      find.descendant(
        of: find.byType(TrainingPlanReader),
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is CustomPaint &&
              '${widget.painter.runtimeType}' == '_PlanChapterRailPainter',
        ),
      ),
      rail,
    );
  });
}
