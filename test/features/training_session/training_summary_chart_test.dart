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

    final box = tester.getRect(find.byType(TrainingSummaryChart));
    await tester.tap(find.byType(TrainingSummaryChart));
    await tester.pump();

    expect(find.textContaining('151 BPM'), findsOneWidget);

    final gesture = await tester.startGesture(box.center);
    await gesture.moveTo(Offset(box.right - 4, box.center.dy));
    await gesture.up();
    await tester.pump();

    expect(find.textContaining('170 BPM'), findsOneWidget);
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
      body: TrainingSummaryChart(
        samples: samples,
        zones: zones,
        startedAt: startedAt,
        endedAt: endedAt,
      ),
    ),
  );
}
