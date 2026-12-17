import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_weights_form.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the first number fills every set, then each set is its own', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host(labels: const <String>['Pull-ups', 'Dips']));

    expect(find.text('reps'), findsNWidgets(2));

    await tester.enterText(_field(1), '1');
    await tester.enterText(_field(1), '12');
    expect(_texts(tester, 1, 4), <String>['12', '12', '12', '12']);
    expect(_texts(tester, 6, 9), <String>['', '', '', '']);

    await tester.enterText(_field(3), '9');
    expect(_texts(tester, 1, 4), <String>['12', '12', '9', '12']);

    await tester.enterText(_field(1), '7');
    expect(_texts(tester, 1, 4), <String>['7', '12', '9', '12']);

    for (var index = 1; index <= 4; index++) {
      await tester.enterText(_field(index), '');
    }
    await tester.enterText(_field(4), '8');
    expect(_texts(tester, 1, 4), <String>['8', '8', '8', '8']);
    expect(_texts(tester, 6, 9), <String>['', '', '', '']);
  });

  testWidgets('logged repetitions stay on their own set', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        labels: const <String>['Pull-ups'],
        initialSetReps: const <List<int?>>[
          <int?>[5, 4, 3, 2],
        ],
      ),
    );

    await tester.enterText(_field(1), '8');
    expect(_texts(tester, 1, 4), <String>['8', '4', '3', '2']);
  });

  testWidgets('tapping a weight selects the whole number', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        labels: const <String>['Pull-ups'],
        initialWeights: const <String>['80'],
      ),
    );

    await tester.tap(_field(0));
    await tester.pump();
    expect(
      tester.widget<TextField>(_field(0)).controller!.selection,
      const TextSelection(baseOffset: 0, extentOffset: 2),
    );
  });
}

Finder _field(int index) => find.byType(TextField).at(index);

List<String> _texts(WidgetTester tester, int from, int to) {
  return <String>[
    for (var index = from; index <= to; index++)
      tester.widget<TextField>(_field(index)).controller!.text,
  ];
}

Widget _host({
  required List<String> labels,
  List<String> initialWeights = const <String>[],
  List<List<int?>> initialSetReps = const <List<int?>>[],
}) {
  return ProviderScope(
    overrides: [measurementSystemProvider.overrideWith(_FixedUnits.new)],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: Scaffold(
        body: ExerciseWeightsForm(
          labels: labels,
          sets: 4,
          initialWeights: initialWeights,
          initialSetReps: initialSetReps,
          onSave: (List<String> weights, List<List<int?>> setReps) async {},
        ),
      ),
    ),
  );
}

class _FixedUnits extends MeasurementSystemController {
  @override
  MeasurementSystem build() => MeasurementSystem.metric;
}
