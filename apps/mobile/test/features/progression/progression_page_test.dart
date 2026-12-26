import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/effort_span.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/progression/data/progress_layout_store.dart';
import 'package:fitness_challenge/features/progression/domain/program_targets.dart';
import 'package:fitness_challenge/features/progression/domain/training_progress.dart';
import 'package:fitness_challenge/features/progression/presentation/pages/progress_detail_page.dart';
import 'package:fitness_challenge/features/progression/presentation/pages/progression_page.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  testWidgets('the list names every lift with its estimated maximum', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(_strengthTrainings));
    await tester.pumpAndSettle();

    expect(find.text('STRENGTH'), findsOneWidget);
    expect(find.text('Weighted pull-ups'), findsOneWidget);
    expect(find.text('Deadlift'), findsOneWidget);
    expect(find.text('35 kg'), findsOneWidget);
    expect(find.text('111 kg'), findsOneWidget);
    expect(find.text('+3.5'), findsOneWidget);
    expect(find.textContaining('at least two trainings'), findsNothing);
    // Nothing to compare with before a program runs.
    expect(find.textContaining('Week'), findsNothing);
    expect(find.text('on plan'), findsNothing);
  });

  testWidgets('pounds are shown to an athlete who uses them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(_strengthTrainings, units: MeasurementSystem.imperial),
    );
    await tester.pumpAndSettle();

    expect(find.text('245 lb'), findsOneWidget);
  });

  testWidgets('the grid keeps the recovery with its training', (
    WidgetTester tester,
  ) async {
    final List<SavedTraining> trainings = <SavedTraining>[_simulation];
    await tester.pumpWidget(_host(trainings));
    await tester.pumpAndSettle();
    expect(find.text('RECOVERY IN 60 SECONDS'), findsOneWidget);
    expect(find.text('Gold simulation'), findsNWidgets(2));

    await tester.pumpWidget(_host(trainings, layout: ProgressLayout.grid));
    await tester.pumpAndSettle();
    expect(find.text('RECOVERY IN 60 SECONDS'), findsNothing);
    expect(find.text('GOLD SIMULATION'), findsOneWidget);
    expect(find.text('Reps per minute'), findsOneWidget);
    expect(find.text('Drop in 60 seconds'), findsOneWidget);
    expect(find.text('−40 BPM'), findsOneWidget);
  });

  testWidgets('the detail switches between the lifts and lists the sets', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final TrainingProgress progress = trainingProgress(
      _strengthTrainings,
      bodyWeightKg: 80,
    );
    final List<ProgressMetric> lifts = progress.sections.single.metrics;
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: ProgressDetailBody(
            metrics: progressNeighbors(progress, lifts.first),
            opened: lifts.first,
            units: MeasurementSystem.metric,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ESTIMATED MAXIMUM'), findsOneWidget);
    expect(find.text('VOLUME'), findsOneWidget);
    expect(find.text('20 kg · 5, 5'), findsNWidgets(2));

    await tester.tap(find.text('Deadlift'));
    await tester.pumpAndSettle();
    expect(find.text('100 kg · 4, 4'), findsOneWidget);
    expect(find.text('20 kg · 5, 5'), findsNothing);
  });

  testWidgets('a running plan puts its range and the verdict into the detail', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final TrainingProgress progress = trainingProgress(
      _strengthTrainings,
      targets: ProgramTargets(
        ProgramCalendar(
          productId: 'professional',
          startDate: DateTime(2026, 6, 1),
          inputs: const ProgramInputs(length: PreparationLength.threeMonths),
        ),
      ),
      now: DateTime(2026, 6, 9),
    );
    await tester.pumpWidget(_app(ProgressionBody(
      progress: progress,
      units: MeasurementSystem.metric,
      onRefresh: () async {},
    )));
    await tester.pumpAndSettle();
    expect(find.text('Week 2 of 12'), findsOneWidget);
    // The example athlete lifts much more than these two trainings.
    expect(find.text('below plan'), findsWidgets);

    final ProgressMetric deadlift = progress.sections.single.metrics.last;
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: ProgressDetailBody(
            metrics: <ProgressMetric>[deadlift],
            opened: deadlift,
            units: MeasurementSystem.metric,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Plan for the week'), findsOneWidget);
    expect(find.text('Maximum from the first test'), findsOneWidget);
  });

  testWidgets('two falling weeks show the advice of the program', (
    WidgetTester tester,
  ) async {
    final TrainingProgress progress = trainingProgress(
      <SavedTraining>[
        for (final (int day, int chin, int deadlift) in <(int, int, int)>[
          (1, 3, 5),
          (8, 3, 4),
          (15, 4, 3),
        ])
          SavedTraining(
            id: 'falling-$day',
            startedAt: DateTime(2026, 6, day, 8),
            endedAt: DateTime(2026, 6, day, 9),
            samples: const <HeartRateMeasurement>[],
            kind: TrainingKind.strength,
            exerciseWeights: const <String>['5 kg', '100 kg'],
            exerciseSetReps: <List<int?>>[
              <int?>[chin],
              <int?>[deadlift],
            ],
            exerciseMoves: const <String>['strengthChin', 'strengthDeadlift'],
          ),
      ],
      targets: ProgramTargets(
        ProgramCalendar(
          productId: 'professional',
          startDate: DateTime(2026, 6, 1),
          inputs: const ProgramInputs(length: PreparationLength.threeMonths),
        ),
      ),
      now: DateTime(2026, 6, 16),
    );
    await tester.pumpWidget(
      _app(
        ProgressionBody(
          progress: progress,
          units: MeasurementSystem.metric,
          onRefresh: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Program advice'), findsOneWidget);
    expect(
      find.text(
        'Down for the second week: Deadlift (−2.5 kg). '
        'If you also feel tired, go one step easier.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Go on with the plan in the other exercises.'),
      findsOneWidget,
    );
  });

  testWidgets('the button in the bar changes the look and it is remembered', (
    WidgetTester tester,
  ) async {
    final ProgressLayoutStore store = ProgressLayoutStore.memory();
    Widget button() => ProviderScope(
      key: UniqueKey(),
      overrides: [progressLayoutStoreProvider.overrideWithValue(store)],
      child: _app(
        Consumer(
          builder: (BuildContext context, WidgetRef ref, Widget? child) =>
              TextButton(
                onPressed: ref.read(progressLayoutProvider.notifier).toggle,
                child: Text(ref.watch(progressLayoutProvider).name),
              ),
        ),
      ),
    );
    await tester.pumpWidget(button());
    await tester.pumpAndSettle();
    await tester.tap(find.text('list'));
    await tester.pumpAndSettle();
    expect(find.text('grid'), findsOneWidget);

    await tester.pumpWidget(button());
    await tester.pumpAndSettle();
    expect(find.text('grid'), findsOneWidget);
  });
}

final List<SavedTraining> _strengthTrainings = <SavedTraining>[
  for (final (int day, int repetitions) in <(int, int)>[(1, 3), (8, 4)])
    SavedTraining(
      id: 'strength-$day',
      startedAt: DateTime(2026, 6, day, 8),
      endedAt: DateTime(2026, 6, day, 9),
      samples: const <HeartRateMeasurement>[],
      kind: TrainingKind.strength,
      exerciseWeights: const <String>['20 kg', '100 kg'],
      exerciseSetReps: <List<int?>>[
        const <int?>[5, 5],
        <int?>[repetitions, repetitions],
      ],
      exerciseMoves: const <String>['strengthChin', 'strengthDeadlift'],
    ),
];

final SavedTraining _simulation = SavedTraining(
  id: 'gold',
  startedAt: DateTime(2026, 6, 1, 8),
  endedAt: DateTime(2026, 6, 1, 8, 3),
  exerciseReps: const <int?>[20],
  exerciseMoves: const <String>['goldChin'],
  samples: <HeartRateMeasurement>[
    HeartRateMeasurement(bpm: 170, timestamp: DateTime(2026, 6, 1, 8, 1)),
    HeartRateMeasurement(bpm: 130, timestamp: DateTime(2026, 6, 1, 8, 3)),
  ],
  effortSpans: <EffortSpan>[
    EffortSpan(
      phase: EffortPhase.work,
      exercise: 0,
      round: 0,
      startedAt: DateTime(2026, 6, 1, 8),
      endedAt: DateTime(2026, 6, 1, 8, 2),
      prescribedSeconds: 120,
    ),
  ],
);

Widget _host(
  List<SavedTraining> trainings, {
  ProgressLayout layout = ProgressLayout.list,
  MeasurementSystem units = MeasurementSystem.metric,
}) {
  return _app(
    ProgressionBody(
      progress: trainingProgress(trainings, bodyWeightKg: 80),
      layout: layout,
      units: units,
      onRefresh: () async {},
    ),
  );
}

Widget _app(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark,
    home: Material(child: home),
  );
}
