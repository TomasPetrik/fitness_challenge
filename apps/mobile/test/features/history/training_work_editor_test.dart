import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_summary.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/widgets/training_work_editor.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/third_lift_choice.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final started = DateTime.utc(2026, 11, 29, 15, 23);

  testWidgets('a finished emom without reps offers the fields', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final history = _MemoryHistory();
    await tester.pumpWidget(
      _host(
        history: history,
        training: SavedTraining(
          id: 'emom',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 15)),
          samples: const [],
          kind: TrainingKind.emom,
          emomCounts: const <int>[5, 10],
          exerciseMoves: const <String>['goldChin', 'goldDips'],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CHIN-UPS'), findsOneWidget);
    expect(find.text('DIPS'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '12');
    await tester.ensureVisible(find.text('Save repetitions'));
    await tester.tap(find.text('Save repetitions'));
    await tester.pumpAndSettle();

    expect(history.items.single.exerciseReps, <int?>[12, null]);
    expect(history.items.single.exerciseSetReps.first, <int?>[
      12,
      12,
      12,
      12,
      12,
    ]);
    expect(
      history.items.single.exerciseSetReps.last,
      List<int?>.filled(10, null),
    );
    expect(history.items.single.emomCounts, <int>[5, 10]);
  });

  testWidgets('an older simulation can get its repetitions later', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final history = _MemoryHistory();
    await tester.pumpWidget(
      _host(
        history: history,
        training: SavedTraining(
          id: 'gold',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 24)),
          samples: const [],
          exerciseMoves: <String>[
            for (final StandardMove move in StandardLevel.gold.moves) move.name,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(6));
    await tester.enterText(find.byType(TextField).at(0), '18');
    await tester.enterText(find.byType(TextField).at(5), '12');
    await tester.ensureVisible(find.text('Save repetitions'));
    await tester.tap(find.text('Save repetitions'));
    await tester.pumpAndSettle();

    final SavedTraining saved = history.items.single;
    expect(saved.exerciseReps, <int?>[18, null, null, null, null, 12]);
    // Sets would make the server read a gold session as strength.
    expect(saved.exerciseSetReps, isEmpty);
    expect(saved.kind, TrainingKind.gold);
  });

  testWidgets('logged repetitions open for editing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        history: _MemoryHistory(),
        training: SavedTraining(
          id: 'emom-edit',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 15)),
          samples: const [],
          kind: TrainingKind.emom,
          exerciseReps: const <int?>[10, 8],
          exerciseMoves: const <String>['goldChin', 'goldDips'],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Edit repetitions'));
    await tester.pumpAndSettle();

    expect(find.text('10'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
  });

  testWidgets('a strength session without weights offers the lifts', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final history = _MemoryHistory();
    await tester.pumpWidget(
      _host(
        history: history,
        training: SavedTraining(
          id: 'strength',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 40)),
          samples: const [],
          kind: TrainingKind.strength,
          exerciseMoves: const <String>[
            'strengthChin',
            'strengthDip',
            'strengthDeadlift',
          ],
          exerciseSetReps: const <List<int?>>[
            <int?>[null],
            <int?>[null],
            <int?>[null],
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WEIGHTED PULL-UPS'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).keyboardType,
      const TextInputType.numberWithOptions(decimal: true),
    );
    expect(find.text('reps'), findsNWidgets(3));
    expect(find.text('Save weights'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '24');
    await tester.tap(find.text('Save weights'));
    await tester.pumpAndSettle();

    expect(history.items.single.exerciseWeights.first, '24 kg');
  });

  testWidgets('logged weights open with the stored numbers', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _host(
        history: _MemoryHistory(),
        training: SavedTraining(
          id: 'strength-edit',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 40)),
          samples: const [],
          kind: TrainingKind.strength,
          exerciseWeights: const <String>['24 kg', '', ''],
          exerciseSetReps: const <List<int?>>[
            <int?>[5, 4],
            <int?>[3],
            <int?>[],
          ],
          exerciseMoves: const <String>[
            'strengthChin',
            'strengthDip',
            'strengthSquat',
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edit weights'));
    await tester.pumpAndSettle();

    expect(find.text('24'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.ensureVisible(find.text('Save weights'));
    await tester.tap(find.text('Save weights'));
    await tester.pumpAndSettle();

    expect(find.text('Edit weights'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('a session that lost its names can be told it was a squat', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final history = _MemoryHistory();
    await tester.pumpWidget(
      _host(
        history: history,
        training: SavedTraining(
          id: 'strength-nameless',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 40)),
          samples: const [],
          kind: TrainingKind.strength,
          exerciseWeights: const <String>['24 kg', '30 kg', '100 kg'],
          exerciseSetReps: const <List<int?>>[
            <int?>[5],
            <int?>[5],
            <int?>[5],
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit weights'));
    await tester.pumpAndSettle();

    await tester.tap(
      find
          .descendant(
            of: find.byType(ThirdLiftChoice),
            matching: find.byType(InkWell),
          )
          .last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save weights'));
    await tester.pumpAndSettle();

    final SavedTraining saved = history.items.single;
    expect(saved.exerciseMoves, <String>[
      'strengthChin',
      'strengthDip',
      'strengthSquat',
    ]);
    expect(saved.exerciseWeights.last, '100 kg');
  });
}

Widget _host({
  required TrainingHistoryRepository history,
  required SavedTraining training,
}) {
  return ProviderScope(
    overrides: [
      trainingHistoryRepositoryProvider.overrideWithValue(history),
      lastEmomPlanProvider.overrideWith((Ref ref) async => null),
      lastStrengthPlanProvider.overrideWith((Ref ref) async => null),
      measurementSystemProvider.overrideWith(_FixedUnits.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: Scaffold(body: TrainingWorkEditor(training: training)),
    ),
  );
}

class _FixedUnits extends MeasurementSystemController {
  @override
  MeasurementSystem build() => MeasurementSystem.metric;
}

final class _MemoryHistory implements TrainingHistoryRepository {
  final List<SavedTraining> items = <SavedTraining>[];

  @override
  Stream<List<TrainingSummary>> watchSummaries() async* {
    yield <TrainingSummary>[
      for (final SavedTraining item in items) TrainingSummary.fromSaved(item),
    ];
  }

  @override
  Future<Map<String, TrainingCardExtras>> loadCardExtras() async {
    return <String, TrainingCardExtras>{
      for (final SavedTraining item in items)
        item.id: TrainingCardExtras(
          samples: item.samples,
          effortSpans: item.effortSpans,
        ),
    };
  }

  @override
  Future<List<SavedTraining>> loadAll() async => items;

  @override
  Future<List<SavedTraining>> loadDeleted() async => const <SavedTraining>[];

  @override
  Future<SavedTraining?> load(String id) async => null;

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    items.add(training);
  }

  @override
  Future<void> delete(String id) async {}
}
