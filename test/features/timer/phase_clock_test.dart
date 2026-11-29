import 'package:fitness_challenge/features/timer/presentation/widgets/phase_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the phase clock keeps a finite size in a scrolling list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: const <Widget>[
              PhaseClock(time: '0:45', progress: 0.5, color: Color(0xFF43A047)),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('0:45'), findsOneWidget);
    final ring = tester.getSize(
      find.descendant(
        of: find.byType(PhaseClock),
        matching: find.byType(SizedBox),
      ),
    );
    expect(ring.width, 800 * 2 / 3);
    expect(ring.height, ring.width);
    expect(
      tester.widget<Text>(find.text('0:45')).style?.fontSize,
      PhaseClock.timeStyle.fontSize,
    );
  });

  testWidgets('the phase clock keeps the same text size for every reading', (
    WidgetTester tester,
  ) async {
    Future<double?> fontSize(String time) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PhaseClock(
              time: time,
              progress: 0.2,
              color: const Color(0xFF43A047),
            ),
          ),
        ),
      );
      return tester.widget<Text>(find.text(time)).style?.fontSize;
    }

    final shortReading = await fontSize('0:05');
    final longReading = await fontSize('10:00');
    expect(shortReading, PhaseClock.timeStyle.fontSize);
    expect(longReading, shortReading);
  });
}
