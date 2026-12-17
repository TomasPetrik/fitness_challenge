import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_reps_form.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'the first minute fills the others, then each minute is its own',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _host(
          labels: const <String>['Chin-ups', 'Dips'],
          rounds: const <int>[4, 4],
        ),
      );

      expect(find.text('reps'), findsNWidgets(2));

      await tester.enterText(_field(0), '1');
      await tester.enterText(_field(0), '12');
      expect(_texts(tester, 0, 3), <String>['12', '12', '12', '12']);
      expect(_texts(tester, 4, 7), <String>['', '', '', '']);

      await tester.enterText(_field(3), '9');
      expect(_texts(tester, 0, 3), <String>['12', '12', '12', '9']);

      await tester.enterText(_field(0), '7');
      expect(_texts(tester, 0, 3), <String>['7', '12', '12', '9']);

      for (var index = 0; index < 4; index++) {
        await tester.enterText(_field(index), '');
      }
      await tester.enterText(_field(3), '8');
      expect(_texts(tester, 0, 3), <String>['8', '8', '8', '8']);
      expect(_texts(tester, 4, 7), <String>['', '', '', '']);
    },
  );

  testWidgets('a stored count fills every minute and a later edit stays put', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        labels: const <String>['Chin-ups'],
        rounds: const <int>[4],
        initialReps: const <int?>[10],
      ),
    );

    expect(_texts(tester, 0, 3), <String>['10', '10', '10', '10']);
    await tester.enterText(_field(3), '7');
    expect(_texts(tester, 0, 3), <String>['10', '10', '10', '7']);
  });

  testWidgets('logged minutes stay on their own minute', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        labels: const <String>['Chin-ups'],
        rounds: const <int>[4],
        initialSetReps: const <List<int?>>[
          <int?>[5, 4, 3, 2],
        ],
      ),
    );

    await tester.enterText(_field(0), '8');
    expect(_texts(tester, 0, 3), <String>['8', '4', '3', '2']);
  });

  testWidgets('tapping a count selects the whole number', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        labels: const <String>['Chin-ups'],
        rounds: const <int>[2],
        initialSetReps: const <List<int?>>[
          <int?>[12, 8],
        ],
      ),
    );

    await tester.tap(_field(0));
    await tester.pump();
    expect(
      tester.widget<TextField>(_field(0)).controller!.selection,
      const TextSelection(baseOffset: 0, extentOffset: 2),
    );

    await tester.pumpWidget(
      _host(
        labels: const <String>['Chin-ups'],
        rounds: const <int>[1],
        initialReps: const <int?>[10],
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
  required List<int> rounds,
  List<int?> initialReps = const <int?>[],
  List<List<int?>> initialSetReps = const <List<int?>>[],
}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark,
    home: Scaffold(
      body: ExerciseRepsForm(
        exerciseCount: labels.length,
        labels: labels,
        rounds: rounds,
        initialReps: initialReps,
        initialSetReps: initialSetReps,
        onSave: (List<List<int?>> minutes) async {},
      ),
    ),
  );
}
