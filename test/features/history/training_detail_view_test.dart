import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_detail_view.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_summary_chart.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final started = DateTime.utc(2026, 11, 29, 15, 23);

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

    expect(find.text('CARDIO INTERVALS'), findsOneWidget);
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
    expect(find.text('HEART RATE'), findsNothing);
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

    expect(find.text('OUTPUT'), findsOneWidget);
    expect(find.text('DURATION'), findsOneWidget);
    expect(find.text('MAX HR'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);
    expect(find.text('CHIN-UPS'), findsOneWidget);
    expect(find.text('DIPS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _host(SavedTraining training) {
  return ProviderScope(
    overrides: [athleteProfileProvider.overrideWith(_ReadyProfile.new)],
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
