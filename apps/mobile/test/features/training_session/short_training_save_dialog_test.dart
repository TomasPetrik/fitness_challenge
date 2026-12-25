import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_session/domain/short_training.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/short_training_save_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('two minutes is long enough to keep', () {
    expect(
      trainingNeedsSaveChoice(const Duration(minutes: 1, seconds: 59)),
      isTrue,
    );
    expect(trainingNeedsSaveChoice(const Duration(minutes: 2)), isFalse);
    expect(
      trainingNeedsSaveChoice(
        const Duration(seconds: 29),
        kind: TrainingKind.speedFit,
      ),
      isTrue,
    );
    expect(
      trainingNeedsSaveChoice(
        const Duration(seconds: 30),
        kind: TrainingKind.speedFit,
      ),
      isFalse,
    );
  });

  test('a Speed Fit attempt needs three seconds for each repetition', () {
    expect(
      <int?, int>{
        for (final int? count in <int?>[4, 5, 6, 7, 8, 9, 10, null])
          count: minimumSpeedFitAttempt(count).inSeconds,
      },
      <int?, int>{4: 12, 5: 15, 6: 18, 7: 21, 8: 24, 9: 27, 10: 30, null: 30},
    );
    bool asks(int seconds) => trainingNeedsSaveChoice(
      Duration(seconds: seconds),
      kind: TrainingKind.speedFit,
      minimum: minimumSpeedFitAttempt(5),
    );
    expect(asks(14), isTrue);
    expect(asks(15), isFalse);
  });

  testWidgets('save and delete are the two choices', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.text('This training lasted less than 2 minutes.'),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsNothing);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('result: false'), findsOneWidget);
  });

  testWidgets('cancel leaves the session running', (WidgetTester tester) async {
    await tester.pumpWidget(_harness(allowCancel: true));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('result: null'), findsOneWidget);
  });

  testWidgets('save keeps the training', (WidgetTester tester) async {
    await tester.pumpWidget(_harness());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('result: true'), findsOneWidget);
  });
}

Widget _harness({bool allowCancel = false}) {
  final result = ValueNotifier<String>('none');
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: ValueListenableBuilder<String>(
      valueListenable: result,
      builder: (BuildContext context, String value, Widget? child) {
        return Scaffold(
          body: Column(
            children: <Widget>[
              TextButton(
                onPressed: () async {
                  final choice = await showShortTrainingSaveDialog(
                    context,
                    allowCancel: allowCancel,
                  );
                  result.value = '$choice';
                },
                child: const Text('open'),
              ),
              Text('result: $value'),
            ],
          ),
        );
      },
    ),
  );
}
