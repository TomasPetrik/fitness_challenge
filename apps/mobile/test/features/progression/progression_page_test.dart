import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/presentation/pages/progression_page.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an empty board asks the athlete to start training', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(const <SavedTraining>[]));
    await tester.pumpAndSettle();

    final Finder message = find.text(
      'Start a training. Progress data starts to show after you finish at least two trainings.',
    );
    expect(message, findsOneWidget);
    expect(
      tester.getCenter(message),
      tester.getCenter(find.byType(ProgressionBody)),
    );
  });

  testWidgets('one finished strength session shows its three volumes', (
    WidgetTester tester,
  ) async {
    final DateTime started = DateTime.utc(2026, 6, 1, 8);
    await tester.pumpWidget(
      _host(<SavedTraining>[
        SavedTraining(
          id: 'one',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 40)),
          samples: const <HeartRateMeasurement>[],
          kind: TrainingKind.strength,
          exerciseWeights: const <String>['20 kg', '40 kg', '100 kg'],
          exerciseSetReps: const <List<int?>>[
            <int?>[5, 5, 2],
            <int?>[5, 5],
            <int?>[3, 3, 3],
          ],
          exerciseMoves: const <String>[
            'strengthChin',
            'strengthDip',
            'strengthDeadlift',
          ],
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('STRENGTH'), findsOneWidget);
    expect(find.text('Weighted pull-ups'), findsOneWidget);
    expect(find.text('Weighted dips'), findsOneWidget);
    expect(find.text('Deadlift'), findsOneWidget);
    expect(find.text('240'), findsOneWidget);
    expect(find.text('400'), findsOneWidget);
    expect(find.text('900'), findsOneWidget);
    expect(find.textContaining('at least two trainings'), findsNothing);
  });

  testWidgets('two strength graphs share one exercise legend', (
    WidgetTester tester,
  ) async {
    final DateTime started = DateTime.utc(2026, 6, 1, 8);
    await tester.pumpWidget(
      _host(<SavedTraining>[
        SavedTraining(
          id: 'strength',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 40)),
          kind: TrainingKind.strength,
          exerciseWeights: const <String>['20 kg', '40 kg'],
          exerciseSetReps: const <List<int?>>[
            <int?>[5, 5, 2],
            <int?>[5, 5],
          ],
          exerciseMoves: const <String>['strengthChin', 'strengthDip'],
          samples: <HeartRateMeasurement>[
            HeartRateMeasurement(
              bpm: 160,
              timestamp: started.add(const Duration(seconds: 20)),
            ),
            HeartRateMeasurement(
              bpm: 140,
              timestamp: started.add(const Duration(minutes: 2)),
            ),
            HeartRateMeasurement(
              bpm: 170,
              timestamp: started.add(const Duration(minutes: 2, seconds: 20)),
            ),
            HeartRateMeasurement(
              bpm: 145,
              timestamp: started.add(const Duration(minutes: 4)),
            ),
          ],
          effortSpans: <EffortSpan>[
            EffortSpan(
              phase: EffortPhase.work,
              exercise: 0,
              round: 0,
              startedAt: started,
              endedAt: started.add(const Duration(minutes: 1)),
              prescribedSeconds: 40,
            ),
            EffortSpan(
              phase: EffortPhase.work,
              exercise: 1,
              round: 0,
              startedAt: started.add(const Duration(minutes: 2)),
              endedAt: started.add(const Duration(minutes: 3)),
              prescribedSeconds: 40,
            ),
            EffortSpan(
              phase: EffortPhase.rest,
              exercise: 1,
              round: 0,
              startedAt: started.add(const Duration(minutes: 3)),
              endedAt: started.add(const Duration(minutes: 4)),
              prescribedSeconds: 60,
            ),
          ],
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Weighted pull-ups'), findsOneWidget);
    expect(find.text('Weighted dips'), findsOneWidget);
    expect(find.text('KG × REPETITIONS'), findsOneWidget);
    expect(find.text('HEART RATE'), findsOneWidget);
    expect(find.text('Average peak BPM'), findsOneWidget);
    expect(find.text('After rest'), findsOneWidget);
  });

  testWidgets('a standard shows timing and heart rate graphs', (
    WidgetTester tester,
  ) async {
    final DateTime started = DateTime.utc(2026, 6, 1, 8);
    await tester.pumpWidget(
      _host(<SavedTraining>[
        SavedTraining(
          id: 'gold',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 12)),
          exerciseReps: const <int?>[20, 15],
          exerciseMoves: const <String>['goldChin', 'goldDips'],
          samples: <HeartRateMeasurement>[
            HeartRateMeasurement(
              bpm: 160,
              timestamp: started.add(const Duration(seconds: 20)),
            ),
            HeartRateMeasurement(
              bpm: 140,
              timestamp: started.add(const Duration(minutes: 1)),
            ),
            HeartRateMeasurement(
              bpm: 175,
              timestamp: started.add(const Duration(minutes: 1, seconds: 20)),
            ),
            HeartRateMeasurement(
              bpm: 150,
              timestamp: started.add(const Duration(minutes: 2)),
            ),
          ],
          effortSpans: <EffortSpan>[
            EffortSpan(
              phase: EffortPhase.work,
              exercise: 0,
              round: 0,
              startedAt: started,
              endedAt: started.add(const Duration(seconds: 45)),
              prescribedSeconds: 45,
            ),
            EffortSpan(
              phase: EffortPhase.work,
              exercise: 1,
              round: 0,
              startedAt: started.add(const Duration(minutes: 1)),
              endedAt: started.add(const Duration(minutes: 1, seconds: 45)),
              prescribedSeconds: 45,
            ),
            EffortSpan(
              phase: EffortPhase.rest,
              exercise: 1,
              round: 0,
              startedAt: started.add(const Duration(minutes: 1, seconds: 45)),
              endedAt: started.add(const Duration(minutes: 2)),
              prescribedSeconds: 15,
            ),
          ],
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('DURATION, WORK AND REST'), findsOneWidget);
    expect(find.text('HEART RATE'), findsOneWidget);
    expect(find.text('Average peak BPM'), findsOneWidget);
    expect(find.text('After rest'), findsOneWidget);
    expect(find.text('Time'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Rest'), findsOneWidget);
    expect(find.text('REPETITIONS'), findsNothing);
  });
}

Widget _host(List<SavedTraining> trainings) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark,
    home: ProgressionBody(
      progress: trainingProgress(trainings),
      units: MeasurementSystem.metric,
      onRefresh: () async {},
    ),
  );
}
