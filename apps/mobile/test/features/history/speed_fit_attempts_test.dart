import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/chart_section.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/speed_fit_attempts.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/pages/training_history_page.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/history_training_card.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/speed_fit_attempt_pager.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../golden/golden_test_data.dart';

final DateTime _day = DateTime(2026, 11, 20, 18);

SavedTraining _attempt(
  int number, {
  required int tenths,
  int? bpm,
  Duration after = Duration.zero,
}) {
  final DateTime started = _day.add(Duration(minutes: 5 * number) + after);
  return SavedTraining(
    id: 'attempt-$number',
    startedAt: started,
    endedAt: started.add(Duration(milliseconds: tenths * 100)),
    samples: <HeartRateMeasurement>[
      if (bpm != null)
        for (var second = 0; second < 30; second++)
          HeartRateMeasurement(
            bpm: bpm,
            timestamp: started.add(Duration(seconds: second)),
          ),
    ],
    kind: TrainingKind.speedFit,
  );
}

SavedTraining _emom(DateTime started) {
  return SavedTraining(
    id: 'emom-${started.minute}',
    startedAt: started,
    endedAt: started.add(const Duration(minutes: 20)),
    samples: const <HeartRateMeasurement>[],
    kind: TrainingKind.emom,
  );
}

class _NoProfile extends AthleteProfileController {
  @override
  AthleteProfileState build() => const AthleteProfileNeeded();
}

Future<void> _open(WidgetTester tester, List<SavedTraining> trainings) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final GoRouter router = GoRouter(
    initialLocation: '/history',
    routes: <RouteBase>[
      GoRoute(
        path: '/history',
        builder: (_, _) => const TrainingHistoryPage(),
        routes: <RouteBase>[
          GoRoute(
            path: ':id',
            builder: (_, GoRouterState state) =>
                TrainingHistoryDetailPage(id: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        trainingHistoryRepositoryProvider.overrideWithValue(
          MemoryTrainingHistoryRepository(trainings),
        ),
        athleteProfileProvider.overrideWith(_NoProfile.new),
        heartRateZonesProvider.overrideWithValue(
          HeartRateZoneScale.fromProfile(const HeartRateProfile(ageYears: 30)),
        ),
      ],
      child: MaterialApp.router(
        locale: const Locale('en'),
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _value(String value) {
  return find.byWidgetPredicate(
    (Widget widget) =>
        widget is Text &&
        (widget.textSpan?.toPlainText().startsWith('$value ') ?? false),
  );
}

void main() {
  test('attempts of a day share one row where the first one was', () {
    final List<TrainingSummary> newestFirst = <SavedTraining>[
      _attempt(3, tenths: 400),
      _emom(_day.add(const Duration(minutes: 12))),
      _attempt(2, tenths: 410),
      _attempt(1, tenths: 420),
      _emom(_day),
      _attempt(0, tenths: 500, after: const Duration(days: -1)),
    ].map(TrainingSummary.fromSaved).toList();

    expect(
      <List<String>>[
        for (final List<TrainingSummary> row in historyRows(newestFirst))
          <String>[for (final TrainingSummary part in row) part.id],
      ],
      <List<String>>[
        <String>['emom-12'],
        <String>['attempt-1', 'attempt-2', 'attempt-3'],
        <String>['emom-0'],
        <String>['attempt-0'],
      ],
    );
  });

  test('an attempt is compared with the one before it on the same day', () {
    final List<TrainingSummary> trainings = <SavedTraining>[
      _attempt(3, tenths: 400),
      _attempt(2, tenths: 410),
      _attempt(1, tenths: 420),
      _attempt(0, tenths: 500, after: const Duration(days: -1)),
    ].map(TrainingSummary.fromSaved).toList();

    expect(
      previousSpeedFitAttempt(trainings, trainings[0].startedAt)?.id,
      'attempt-2',
    );
    expect(previousSpeedFitAttempt(trainings, trainings[2].startedAt), isNull);
  });

  test('the difference equals the difference of the shown times', () {
    // 00:40.0 against 00:41.9, although 1.99 s passed between them.
    expect(
      speedFitDifference(
        const Duration(milliseconds: 40000),
        const Duration(milliseconds: 41990),
      ),
      const Duration(milliseconds: -1900),
    );
  });

  testWidgets('the history shows one card with the number of attempts', (
    WidgetTester tester,
  ) async {
    await _open(tester, <SavedTraining>[
      _attempt(1, tenths: 420, bpm: 120),
      _attempt(2, tenths: 410, bpm: 160),
      _attempt(0, tenths: 500, after: const Duration(days: -1)),
    ]);

    expect(find.byType(HistoryTrainingCard), findsNWidgets(2));
    expect(find.text('2x'), findsOneWidget);
    expect(find.text('1x'), findsOneWidget);
    // Time, average, and maximum of both attempts together.
    expect(find.textContaining('01:23.0'), findsOneWidget);
    expect(_value('140'), findsOneWidget);
    expect(_value('160'), findsOneWidget);
  });

  testWidgets('turning the chart changes the numbers and the zones', (
    WidgetTester tester,
  ) async {
    await _open(tester, <SavedTraining>[
      _attempt(1, tenths: 420, bpm: 120),
      _attempt(2, tenths: 410, bpm: 160),
      _attempt(3, tenths: 433),
    ]);
    await tester.tap(find.byType(HistoryTrainingCard));
    await tester.pumpAndSettle();

    expect(find.text('ATTEMPT 1/3'), findsOneWidget);
    expect(find.text('00:42.0'), findsOneWidget);
    expect(_value('120'), findsNWidgets(2));
    expect(find.text('00:00:42'), findsOneWidget);
    final double zoneOfFirst = tester.getCenter(find.text('00:00:42')).dy;

    await tester.fling(
      find.byType(SpeedFitAttemptPager),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('ATTEMPT 2/3'), findsOneWidget);
    expect(find.text('00:41.0'), findsOneWidget);
    expect(_value('160'), findsNWidgets(2));
    expect(_value('120'), findsNothing);
    expect(tester.getCenter(find.text('00:00:41')).dy, lessThan(zoneOfFirst));

    // An attempt without a strap still has its page and time.
    await tester.fling(
      find.byType(SpeedFitAttemptPager),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('ATTEMPT 3/3'), findsOneWidget);
    expect(find.text('00:43.3'), findsOneWidget);
    expect(
      find.text('No heart rate was recorded in this attempt.'),
      findsOneWidget,
    );
    expect(find.text('TIME IN ZONES'), findsNothing);
  });

  testWidgets('a long press reads the values, a drag turns the page', (
    WidgetTester tester,
  ) async {
    await _open(tester, <SavedTraining>[
      _attempt(1, tenths: 420, bpm: 120),
      _attempt(2, tenths: 410, bpm: 160),
    ]);
    await tester.tap(find.byType(HistoryTrainingCard));
    await tester.pumpAndSettle();

    final Offset center = tester.getCenter(find.byType(TrainingSummaryChart));
    final TestGesture finger = await tester.startGesture(center);
    await tester.pump(const Duration(milliseconds: 600));
    await finger.moveBy(const Offset(-120, 0));
    await tester.pump();
    expect(_bubble('120 BPM'), findsOneWidget);
    expect(find.text('ATTEMPT 1/2'), findsOneWidget);
    await finger.up();
    await tester.pump();
    expect(_bubble('120 BPM'), findsNothing);

    await tester.fling(
      find.byType(SpeedFitAttemptPager),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('ATTEMPT 2/2'), findsOneWidget);
    expect(_bubble('160 BPM'), findsNothing);

    // Full screen shows the attempt that is on the page.
    await tester.tap(find.byIcon(Icons.fullscreen));
    await tester.pumpAndSettle();
    expect(find.text('ATTEMPT 2/2'), findsOneWidget);
    expect(find.byType(SpeedFitAttemptPager), findsNothing);
    await tester.tap(find.byType(TrainingSummaryChart));
    await tester.pump();
    expect(_bubble('160 BPM'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(SpeedFitAttemptPager), findsOneWidget);
  });

  testWidgets('delete removes only the shown attempt', (
    WidgetTester tester,
  ) async {
    await _open(tester, <SavedTraining>[
      _attempt(1, tenths: 420, bpm: 120),
      _attempt(2, tenths: 410, bpm: 160),
    ]);
    await tester.tap(find.byType(HistoryTrainingCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Delete attempt 1/2'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.byType(TrainingHistoryDetailPage), findsOneWidget);
    expect(find.byType(SpeedFitAttemptPager), findsNothing);
    expect(_value('160'), findsNWidgets(2));

    // The last one takes the page with it.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Delete training'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.byType(TrainingHistoryDetailPage), findsNothing);
    expect(find.byType(HistoryTrainingCard), findsNothing);
  });
}

/// A value above the chart. The tiles over it show the same text.
Finder _bubble(String text) {
  return find.descendant(
    of: find.byType(ChartScrubber),
    matching: find.text(text),
  );
}
