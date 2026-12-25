import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/chart_section.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/pulse_level_chart.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_detail_view.dart';
import 'package:fitness_challenge/features/progression/domain/bout_pulse.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final started = DateTime.utc(2026, 11, 29, 15, 23);

  test('the opening countdown stays off the work clock', () {
    final DateTime start = DateTime.utc(2026, 6, 1, 8);
    final BoutPulse afterCountdown = BoutPulse(
      exercise: 0,
      round: 0,
      startedAt: start.add(const Duration(seconds: 5)),
      peak: 160,
    );
    final BoutPulse immediate = BoutPulse(
      exercise: 0,
      round: 0,
      startedAt: start.add(const Duration(milliseconds: 400)),
      peak: 120,
    );

    expect(
      workClockStart(start, <BoutPulse>[afterCountdown]),
      start.add(const Duration(seconds: 5)),
    );
    expect(workClockStart(start, <BoutPulse>[immediate]), start);
  });

  test('an hour-long performance chart uses the heart-rate time marks', () {
    expect(
      pulseLevelAxisClocks(const Duration(hours: 1, minutes: 5, seconds: 14)),
      <String>['0:00:00', '0:16:18', '0:32:37', '0:48:55', '1:05:14'],
    );
  });

  testWidgets('a gold detail names its standard moves', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'gold',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 12)),
          samples: const [],
          exerciseReps: const <int?>[12, null, 8],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CHIN-UPS'), findsOneWidget);
    expect(find.text('DIPS'), findsOneWidget);
    expect(find.text('REPETITIONS'), findsOneWidget);
  });

  testWidgets('cardio detail keeps the heart-rate summary without reps', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'cardio',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 20)),
          samples: const [],
          kind: TrainingKind.cardio,
          exerciseReps: const <int?>[10],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CARDIO INTERVALS'), findsNothing);
    expect(find.text('REPETITIONS'), findsNothing);
    expect(find.text('HEART RATE'), findsNothing);
  });

  testWidgets('a strength detail shows the logged weight and sets', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'strength',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 40)),
          samples: const [],
          kind: TrainingKind.strength,
          exerciseWeights: const <String>['24', ''],
          exerciseSetReps: const <List<int?>>[
            <int?>[5, 4, 3],
            <int?>[],
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('24'), 200);
    await tester.pumpAndSettle();

    expect(find.text('24'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('EXERCISE 2'), findsNothing);
  });

  testWidgets('zone times stay finite when samples span several zones', (
    WidgetTester tester,
  ) async {
    final ended = started.add(const Duration(minutes: 50));
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'emom',
          startedAt: started,
          endedAt: ended,
          kind: TrainingKind.emom,
          samples: <HeartRateMeasurement>[
            HeartRateMeasurement(bpm: 140, timestamp: started),
            HeartRateMeasurement(bpm: 178, timestamp: ended),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('TIME IN ZONES'), 200);
    await tester.pumpAndSettle();

    expect(find.text('TIME IN ZONES'), findsOneWidget);
    expect(find.text('00:25:00'), findsNWidgets(2));
    expect(find.byType(TrainingSummaryChart), findsOneWidget);
    expect(find.text('HEART RATE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an emom detail charts reps per minute times its minutes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'emom-output',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 15)),
          samples: const [],
          kind: TrainingKind.emom,
          exerciseReps: const <int?>[10, 8],
          emomCounts: const <int>[5, 10],
          exerciseMoves: const <String>['goldChin', 'goldDips'],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VOLUME'), findsOneWidget);
    expect(find.text('DURATION'), findsNothing);
    expect(find.text('MAX HR'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);
    expect(find.text('50 · Chin-ups'), findsNothing);
    expect(find.text('CHIN-UPS'), findsOneWidget);
    expect(find.text('DIPS'), findsOneWidget);
    expect(find.text('This training'), findsNothing);
    expect(find.text('Previous training'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an emom detail adds the repetitions of each minute', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'emom-minutes',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 8)),
          samples: const [],
          kind: TrainingKind.emom,
          exerciseSetReps: const <List<int?>>[
            <int?>[10, 10, 8],
          ],
          emomCounts: const <int>[3],
          exerciseMoves: const <String>['goldChin'],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('28'), findsNWidgets(2));
    expect(find.text('10'), findsNWidgets(2));
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Chin-ups'), findsOneWidget);
    expect(find.text('CHIN-UPS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('volume lays the previous EMOM under the current curve', (
    WidgetTester tester,
  ) async {
    final DateTime earlier = started.subtract(const Duration(days: 7));
    final SavedTraining current = SavedTraining(
      id: 'emom-now',
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 15)),
      samples: const [],
      kind: TrainingKind.emom,
      exerciseReps: const <int?>[10, 8],
      emomCounts: const <int>[5, 10],
      exerciseMoves: const <String>['goldChin', 'goldDips'],
    );
    await tester.pumpWidget(
      _host(
        current,
        history: <SavedTraining>[
          current,
          SavedTraining(
            id: 'emom-before',
            startedAt: earlier,
            endedAt: earlier.add(const Duration(minutes: 15)),
            samples: const [],
            kind: TrainingKind.emom,
            exerciseReps: const <int?>[8, 6],
            emomCounts: const <int>[5, 10],
            exerciseMoves: const <String>['goldChin', 'goldDips'],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VOLUME'), findsOneWidget);
    expect(find.text('Previous training'), findsOneWidget);
    expect(find.text('This training'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('strength volume compares weight times set repetitions', (
    WidgetTester tester,
  ) async {
    final DateTime earlier = started.subtract(const Duration(days: 7));
    final SavedTraining current = SavedTraining(
      id: 'strength-now',
      startedAt: started,
      endedAt: started.add(const Duration(minutes: 40)),
      samples: const [],
      kind: TrainingKind.strength,
      exerciseWeights: const <String>['35 kg', '75 kg', '160 kg'],
      exerciseSetReps: const <List<int?>>[
        <int?>[4, 4, 4, 4, 4],
        <int?>[4, 4, 4, 4, 4],
        <int?>[3, 3, 3, 3, 5],
      ],
    );
    await tester.pumpWidget(
      _host(
        current,
        history: <SavedTraining>[
          current,
          SavedTraining(
            id: 'strength-before',
            startedAt: earlier,
            endedAt: earlier.add(const Duration(minutes: 40)),
            samples: const [],
            kind: TrainingKind.strength,
            exerciseWeights: const <String>['33.75 kg', '72.5 kg', '157.5 kg'],
            exerciseSetReps: const <List<int?>>[
              <int?>[3, 2, 3, 3, 2],
              <int?>[3, 3, 2, 3, 2],
              <int?>[2, 2, 1, 2, 4],
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('VOLUME'), findsOneWidget);
    expect(find.text('Previous training'), findsOneWidget);
    expect(find.text('This training'), findsOneWidget);
    expect(find.text('700'), findsOneWidget);
    expect(find.text('1500'), findsOneWidget);
    expect(find.text('2720'), findsOneWidget);
    expect(find.text('DEADLIFT'), findsWidgets);

    // The bubble replaces the number above the point.
    final Offset volume = tester.getCenter(find.text('700'));
    await tester.tapAt(volume);
    await tester.pump();
    expect(find.text('700 kg · +261.25'), findsOneWidget);
    expect(find.text('700'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('700 kg · +261.25'), findsNothing);
    expect(find.text('700'), findsOneWidget);

    // Full screen starts at the highest volume and compares it.
    await tester.tap(find.byIcon(Icons.fullscreen));
    await tester.pumpAndSettle();
    expect(find.text('2720 kg').hitTestable(), findsOneWidget);
    expect(find.text('+987.5').hitTestable(), findsOneWidget);
    expect(find.text('1732.5 kg').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a finished EMOM charts the peak and the drop of each minute', (
    WidgetTester tester,
  ) async {
    final DateTime next = started.add(const Duration(minutes: 1));
    await tester.pumpWidget(
      _host(
        SavedTraining(
          id: 'emom-pulse',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 2)),
          kind: TrainingKind.emom,
          exerciseMoves: const <String>['goldChin'],
          samples: <HeartRateMeasurement>[
            HeartRateMeasurement(
              bpm: 175,
              timestamp: started.add(const Duration(seconds: 20)),
            ),
            HeartRateMeasurement(bpm: 150, timestamp: next),
            HeartRateMeasurement(
              bpm: 188,
              timestamp: next.add(const Duration(seconds: 20)),
            ),
          ],
          effortSpans: <EffortSpan>[
            EffortSpan(
              phase: EffortPhase.work,
              exercise: 0,
              round: 0,
              startedAt: started,
              endedAt: next,
              prescribedSeconds: 60,
            ),
            EffortSpan(
              phase: EffortPhase.work,
              exercise: 0,
              round: 1,
              startedAt: next,
              endedAt: next.add(const Duration(minutes: 1)),
              prescribedSeconds: 60,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('PERFORMANCE'), 200);
    await tester.pumpAndSettle();

    expect(find.text('PERFORMANCE'), findsOneWidget);
    expect(find.text('Chin-ups'), findsOneWidget);
    expect(find.text('This training'), findsNothing);
    expect(find.text('Previous training'), findsNothing);

    final Rect chart = tester.getRect(find.byType(ChartScrubber).first);
    expect(find.textContaining('BPM ·'), findsNothing);
    final TestGesture finger = await tester.startGesture(chart.center);
    await finger.moveTo(Offset(chart.left, chart.center.dy));
    await tester.pump();
    expect(find.text('Chin-ups · 00:00'), findsOneWidget);
    expect(find.text('175 → 150 BPM · −25'), findsOneWidget);

    // The last minute has no drop, because nothing follows it.
    await finger.moveTo(Offset(chart.right, chart.center.dy));
    await tester.pump();
    expect(find.text('Chin-ups · 01:00'), findsOneWidget);
    expect(find.text('188 BPM'), findsOneWidget);
    await finger.up();
    await tester.pump();
    expect(find.textContaining('Chin-ups · '), findsNothing);
  });

  testWidgets('full screen compares an effort with the same earlier round', (
    WidgetTester tester,
  ) async {
    BoutPulse pulse(DateTime at, int round, int peak, int? drop) => BoutPulse(
      exercise: 0,
      round: round,
      startedAt: at.add(Duration(minutes: round)),
      peak: peak,
      drop: drop,
    );
    final DateTime earlier = started.subtract(const Duration(days: 7));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: AppTheme.dark,
        home: Scaffold(
          body: PulseLevelChart(
            pulses: <BoutPulse>[
              pulse(started, 0, 150, 40),
              pulse(started, 1, 170, 50),
              pulse(started, 2, 160, null),
            ],
            startedAt: started,
            endedAt: started.add(const Duration(minutes: 3)),
            // The first round is missing.
            previous: <BoutPulse>[pulse(earlier, 1, 165, 30)],
            previousStartedAt: earlier,
            exerciseNames: const <String>['Dips'],
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.fullscreen));
    await tester.pumpAndSettle();
    expect(find.text('170 BPM').hitTestable(), findsOneWidget);
    expect(find.text('−50').hitTestable(), findsOneWidget);
    expect(find.text('165 → 135').hitTestable(), findsOneWidget);

    final Rect chart = tester.getRect(find.byType(ChartScrubber));
    await tester.tapAt(chart.centerRight - const Offset(4, 0));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('160 BPM').hitTestable(), findsOneWidget);
    // Neither a drop nor the same earlier round.
    expect(find.text('--').hitTestable(), findsNWidgets(2));
  });

  testWidgets('cardio compares only the heart-rate graph with the same type', (
    WidgetTester tester,
  ) async {
    final DateTime earlier = started.subtract(const Duration(days: 3));
    final SavedTraining current = _cardioSession(
      id: 'now',
      at: started,
      workSeconds: 10,
    );
    await tester.pumpWidget(
      _host(
        current,
        history: <SavedTraining>[
          current,
          _cardioSession(id: 'sprint-before', at: earlier, workSeconds: 10),
          _cardioSession(
            id: 'tempo-before',
            at: earlier.add(const Duration(days: 1)),
            workSeconds: 20,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PERFORMANCE'), findsNothing);
    expect(find.text('Previous training'), findsOneWidget);
    expect(find.text('This training'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a different cardio type is not drawn on the heart-rate graph', (
    WidgetTester tester,
  ) async {
    final SavedTraining current = _cardioSession(
      id: 'now',
      at: started,
      workSeconds: 10,
    );
    await tester.pumpWidget(
      _host(
        current,
        history: <SavedTraining>[
          current,
          _cardioSession(
            id: 'tempo-before',
            at: started.subtract(const Duration(days: 2)),
            workSeconds: 20,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Previous training'), findsNothing);
    expect(find.text('This training'), findsNothing);
  });
}

SavedTraining _cardioSession({
  required String id,
  required DateTime at,
  required int workSeconds,
}) {
  return SavedTraining(
    id: id,
    startedAt: at,
    endedAt: at.add(const Duration(minutes: 15)),
    kind: TrainingKind.cardio,
    samples: <HeartRateMeasurement>[
      HeartRateMeasurement(
        bpm: 140,
        timestamp: at.add(const Duration(seconds: 5)),
      ),
      HeartRateMeasurement(
        bpm: 170,
        timestamp: at.add(const Duration(minutes: 2)),
      ),
    ],
    effortSpans: <EffortSpan>[
      EffortSpan(
        phase: EffortPhase.work,
        exercise: 0,
        round: 0,
        startedAt: at,
        endedAt: at.add(Duration(seconds: workSeconds)),
        prescribedSeconds: workSeconds,
      ),
    ],
  );
}

Widget _host(
  SavedTraining training, {
  List<SavedTraining> history = const <SavedTraining>[],
}) {
  return ProviderScope(
    overrides: [
      athleteProfileProvider.overrideWith(_ReadyProfile.new),
      trainingHistoryProvider.overrideWith((Ref ref) async => history),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: Scaffold(body: TrainingDetailView(training: training)),
    ),
  );
}

class _ReadyProfile extends AthleteProfileController {
  @override
  AthleteProfileState build() {
    return const AthleteProfileReady(
      AthleteProfile(
        ageYears: 30,
        sex: Sex.male,
        standards: <TrainingStandard>[TrainingStandard.gold],
      ),
    );
  }
}
