import 'dart:math' as math;

import 'package:fitness_challenge/features/training_session/presentation/widgets/session_dial_face.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rings of the phones from 320 to 480 points, and of a tablet.
const List<double> _rings = <double>[192, 216, 225, 236, 259, 288, 460];

void main() {
  setUpAll(() async {
    final FontLoader oswald = FontLoader('Oswald')
      ..addFont(rootBundle.load('fonts/Oswald.ttf'));
    await oswald.load();
  });

  Future<void> show(
    WidgetTester tester,
    double ring,
    DialContent content, {
    String? clock,
    double textScale = 1,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Center(
            child: MediaQuery.withNoTextScaling(
              child: SizedBox.square(
                dimension: ring,
                child: SessionDialFace(
                  ring: ring,
                  clock: clock,
                  clockColor: Colors.white,
                  content: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How far the capitals of a text reach from the middle of the ring.
  double reach(WidgetTester tester, Finder text) {
    final Offset middle = tester.getCenter(find.byType(SessionDialFace));
    final RenderBox box = tester.renderObject<RenderBox>(text);
    final Text widget = tester.widget<Text>(text);
    final TextPainter painter = TextPainter(
      text: TextSpan(text: widget.data, style: widget.style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: box.size.width + 1);
    var farthest = 0.0;
    for (final line in painter.computeLineMetrics()) {
      final double half = line.width / 2;
      final double base = box.localToGlobal(Offset(0, line.baseline)).dy;
      for (final double y in <double>[
        base,
        base - widget.style!.fontSize! * 0.81,
      ]) {
        farthest = math.max(farthest, Offset(half, y - middle.dy).distance);
      }
    }
    painter.dispose();
    return farthest;
  }

  void expectInside(WidgetTester tester, double ring) {
    for (final Element element in find.byType(Text).evaluate()) {
      final Finder text = find.byWidget(element.widget);
      expect(
        reach(tester, text),
        lessThan(ring / 2 - 10),
        reason: '${tester.widget<Text>(text).data} in a ring of $ring',
      );
    }
  }

  testWidgets('the clock and the name stay inside every ring', (
    WidgetTester tester,
  ) async {
    for (final double ring in _rings) {
      for (final String clock in <String>['1:00', '10:00', '1:08:24']) {
        for (final String name in <String>[
          'KLIKY',
          'DREP S KETTLEBELLOM',
          'НОСКИ К ПЕРЕКЛАДИНЕ',
        ]) {
          final DialLabel label = DialLabel(name, Colors.red, name: true);
          for (final DialLabel? above in <DialLabel?>[
            null,
            const DialLabel('ODDYCH', Colors.green),
          ]) {
            await show(
              tester,
              ring,
              DialContent(above: above, label: label),
              clock: clock,
            );
            expectInside(tester, ring);
          }
        }
      }
    }
  });

  testWidgets('a strength set stays inside every ring', (
    WidgetTester tester,
  ) async {
    for (final double ring in _rings) {
      await show(
        tester,
        ring,
        const DialContent(
          above: DialLabel('+162,5 KG', Colors.red),
          label: DialLabel('ПОДТЯГИВАНИЯ С ВЕСОМ', Colors.white, name: true),
          under: DialLabel('ПОДХОД 12 / 12', Colors.red),
        ),
      );
      expectInside(tester, ring);
    }
  });

  testWidgets('the clock does not move when the exercise changes', (
    WidgetTester tester,
  ) async {
    final Set<Rect> places = <Rect>{};
    for (final String name in <String>['KLIKY', 'DREP S KETTLEBELLOM']) {
      await show(
        tester,
        216,
        DialContent(label: DialLabel(name, Colors.red, name: true)),
        clock: '1:00',
      );
      places.add(tester.getRect(find.text('1:00')));
    }
    expect(places, hasLength(1));
  });

  testWidgets('a word is never broken', (WidgetTester tester) async {
    for (final double ring in _rings) {
      await show(
        tester,
        ring,
        const DialContent(
          label: DialLabel('ŠVIH KETTLEBELLOM', Colors.red, name: true),
        ),
        clock: '1:00',
      );
      final Text name = tester.widget<Text>(find.textContaining('ŠVIH'));
      expect(name.data!.split(RegExp(r'\s')), <String>['ŠVIH', 'KETTLEBELLOM']);
      expect(name.softWrap, isFalse);
    }
  });

  testWidgets('a counter in the corner stays clear of the ring', (
    WidgetTester tester,
  ) async {
    for (final (double width, bool bottom) in <(double, bool)>[
      for (final double width in <double>[320, 360, 375, 393, 432, 480])
        for (final bool bottom in <bool>[false, true]) (width, bottom),
    ]) {
      final double ring = width * 3 / 5;
      final double side = (width - 24 - ring) / 2;
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: width - 24,
              height: ring,
              child: Stack(
                children: <Widget>[
                  Positioned(
                    right: 0,
                    top: bottom ? null : SessionCornerMark.inset,
                    bottom: bottom ? SessionCornerMark.inset : null,
                    child: SessionCornerMark(
                      label: 'Opakovania',
                      value: '120 / 120',
                      ring: ring,
                      side: side,
                      bottom: bottom,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final Offset middle = tester.getCenter(find.byType(Stack).last);
      final Rect number = tester.getRect(
        find.textContaining('120', findRichText: true),
      );
      // Figures stand on the baseline, the line box goes on under it.
      final Offset nearest = bottom
          ? number.topLeft
          : number.bottomLeft - Offset(0, number.height * 0.19);
      expect(
        (nearest - middle).distance,
        greaterThan(ring / 2 - 2),
        reason: 'display $width, bottom: $bottom',
      );
    }
  });
}
