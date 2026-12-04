import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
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

    expect(
      find.text(
        'Start a training. Progress data starts to show after you finish at least two trainings.',
      ),
      findsOneWidget,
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

    expect(find.text('STRENGTH'), findsWidgets);
    expect(find.text('Weighted pull-ups'), findsOneWidget);
    expect(find.text('Weighted dips'), findsOneWidget);
    expect(find.text('Deadlift'), findsOneWidget);
    expect(find.text('240'), findsOneWidget);
    expect(find.text('400'), findsOneWidget);
    expect(find.text('900'), findsOneWidget);
    expect(find.textContaining('at least two trainings'), findsNothing);
  });
}

Widget _host(List<SavedTraining> trainings) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark,
    home: ProgressionBody(
      trainings: trainings,
      units: MeasurementSystem.metric,
      onRefresh: () async {},
    ),
  );
}
