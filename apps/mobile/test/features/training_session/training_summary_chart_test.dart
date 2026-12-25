import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 11, 30, 15);
  const zones = HeartRateZoneScale(
    maxBpm: 190,
    zones: <HeartRateZone>[
      HeartRateZone(number: 1, lowerBpm: 95, upperBpm: 114),
      HeartRateZone(number: 2, lowerBpm: 114, upperBpm: 133),
      HeartRateZone(number: 3, lowerBpm: 133, upperBpm: 152),
      HeartRateZone(number: 4, lowerBpm: 152, upperBpm: 171),
      HeartRateZone(number: 5, lowerBpm: 171, upperBpm: 190),
    ],
  );

  setUp(() {
    addTearDown(() async {
      await AppOrientation.lockPortrait();
      await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    });
  });

  testWidgets('dragging the chart reads the pulse at that time', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        samples: <HeartRateMeasurement>[
          HeartRateMeasurement(bpm: 110, timestamp: start),
          HeartRateMeasurement(
            bpm: 151,
            timestamp: start.add(const Duration(seconds: 15)),
          ),
          HeartRateMeasurement(
            bpm: 170,
            timestamp: start.add(const Duration(seconds: 30)),
          ),
        ],
        zones: zones,
        startedAt: start,
        endedAt: start.add(const Duration(seconds: 30)),
      ),
    );

    expect(find.textContaining('BPM'), findsNothing);

    final Finder chart = find.byType(TrainingSummaryChart);
    final Rect box = tester.getRect(chart);
    expect(box.left, 16);
    expect(box.right, tester.getSize(find.byType(Scaffold)).width - 16);
    await tester.tap(chart);
    await tester.pump();
    expect(find.text('0:00:15'), findsOneWidget);
    expect(find.text('151 BPM'), findsOneWidget);
    // Nothing moves when the value appears.
    expect(tester.getRect(chart), box);

    final TestGesture gesture = await tester.startGesture(box.center);
    await gesture.moveTo(Offset(box.right - 4, box.center.dy));
    await tester.pump();
    expect(find.text('170 BPM'), findsOneWidget);

    await gesture.up();
    await tester.pump();
    expect(find.textContaining('BPM'), findsNothing);
  });

  testWidgets('a tapped value leaves on its own', (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        samples: <HeartRateMeasurement>[
          HeartRateMeasurement(bpm: 110, timestamp: start),
        ],
        zones: zones,
        startedAt: start,
        endedAt: start.add(const Duration(seconds: 30)),
      ),
    );

    await tester.tap(find.byType(TrainingSummaryChart));
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('110 BPM'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('110 BPM'), findsNothing);
  });

  testWidgets('full screen keeps the last value above the chart', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        samples: <HeartRateMeasurement>[
          HeartRateMeasurement(bpm: 110, timestamp: start),
          HeartRateMeasurement(
            bpm: 170,
            timestamp: start.add(const Duration(seconds: 15)),
          ),
          HeartRateMeasurement(
            bpm: 90,
            timestamp: start.add(const Duration(seconds: 30)),
          ),
        ],
        zones: zones,
        startedAt: start,
        endedAt: start.add(const Duration(seconds: 30)),
      ),
    );
    await tester.tap(find.byIcon(Icons.fullscreen));
    await tester.pumpAndSettle();

    // The highest point is selected before the first touch.
    expect(_shown('170 BPM'), findsOneWidget);
    expect(_shown('89 %'), findsOneWidget);
    expect(_shown('4'), findsOneWidget);

    final Rect box = tester.getRect(find.byType(TrainingSummaryChart));
    final double time = tester.getTopLeft(_shown('0:00:15')).dx;
    final TestGesture finger = await tester.startGesture(box.center);
    await finger.moveTo(Offset(box.left + 40, box.center.dy));
    await finger.up();
    await tester.pump(const Duration(seconds: 5));
    expect(_shown('110 BPM'), findsOneWidget);
    expect(_shown('170 BPM'), findsNothing);
    expect(tester.getTopLeft(_shown('0:00:00')).dx, time);

    await tester.tapAt(Offset(box.right - 30, box.center.dy));
    await tester.pump(const Duration(seconds: 5));
    expect(_shown('90 BPM'), findsOneWidget);
    // Below the first zone.
    expect(_shown('--'), findsOneWidget);
  });

  testWidgets('full screen opens the chart sideways and closes again', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        samples: const <HeartRateMeasurement>[],
        zones: zones,
        startedAt: start,
        endedAt: start.add(const Duration(minutes: 1)),
      ),
    );

    await tester.tap(find.byIcon(Icons.fullscreen));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.byIcon(Icons.fullscreen), findsNothing);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.fullscreen), findsOneWidget);
  });
}

/// A text on screen, without the invisible ones that hold the columns.
Finder _shown(String text) => find.text(text).hitTestable();

Widget _host({
  required List<HeartRateMeasurement> samples,
  required HeartRateZoneScale zones,
  required DateTime startedAt,
  required DateTime endedAt,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark,
    home: Scaffold(
      body: HeartRateChart(
        samples: samples,
        zones: zones,
        startedAt: startedAt,
        endedAt: endedAt,
      ),
    ),
  );
}
