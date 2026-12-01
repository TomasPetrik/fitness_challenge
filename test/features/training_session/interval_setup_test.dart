import 'dart:io';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/interval_setup_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each training keeps its own work, rest, and rounds', () async {
    final directory = await Directory.systemTemp.createTemp('interval_plan');
    addTearDown(() => directory.delete(recursive: true));
    final store = IntervalPlanStore(() async => directory);

    expect(await store.load(TrainingKind.gold), isNull);

    const gold = IntervalPlan(
      work: Duration(minutes: 2),
      rest: Duration(seconds: 30),
      rounds: 4,
    );
    const cardio = IntervalPlan(
      work: Duration(seconds: 40),
      rest: Duration(seconds: 20),
      rounds: 10,
    );
    await store.save(TrainingKind.gold, gold);
    await store.save(TrainingKind.cardio, cardio);

    final storedGold = await store.load(TrainingKind.gold);
    final storedCardio = await store.load(TrainingKind.cardio);
    expect(storedGold?.work, gold.work);
    expect(storedGold?.rest, gold.rest);
    expect(storedGold?.rounds, 4);
    expect(storedCardio?.work, cardio.work);
    expect(storedCardio?.rounds, 10);
    expect(storedCardio?.modality, isNull);
    expect(storedGold?.modality, isNull);
    expect(storedGold?.length, const Duration(minutes: 9, seconds: 30));
  });

  test('a broken saved plan is ignored', () {
    expect(IntervalPlan.tryParse('nope'), isNull);
    expect(
      IntervalPlan.tryParse(<String, Object?>{
        'workSeconds': 120,
        'restSeconds': '2:00',
        'rounds': 6,
      }),
      isNull,
    );
  });

  testWidgets('the dialog steps the rounds and returns the plan', (
    WidgetTester tester,
  ) async {
    IntervalPlan? chosen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sk'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: Builder(
          builder: (BuildContext context) {
            return FilledButton(
              onPressed: () async {
                chosen = await showIntervalSetupDialog(
                  context,
                  initial: IntervalPlan.defaults(TrainingKind.gold),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('NASTAV TRÉNING'), findsOneWidget);
    expect(find.text('22:00'), findsOneWidget);
    expect(find.text('Práca 02:00'), findsOneWidget);
    expect(find.text('Oddych 02:00'), findsOneWidget);
    expect(find.text('Kolá 6'), findsOneWidget);
    expect(find.text('Bežky'), findsNothing);

    await tester.tap(find.byKey(const Key('rounds-increase')));
    await tester.pump();

    expect(find.text('Kolá 7'), findsOneWidget);
    expect(find.text('26:00'), findsOneWidget);

    await tester.tap(find.text('NASTAV'));
    await tester.pumpAndSettle();

    expect(chosen?.rounds, 7);
    expect(chosen?.work, const Duration(minutes: 2));
    expect(chosen?.rest, const Duration(minutes: 2));
  });

  testWidgets('cardio asks which activity the intervals use', (
    WidgetTester tester,
  ) async {
    IntervalPlan? chosen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sk'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: Builder(
          builder: (BuildContext context) {
            return FilledButton(
              onPressed: () async {
                chosen = await showIntervalSetupDialog(
                  context,
                  chooseModality: true,
                  initial: IntervalPlan.defaults(TrainingKind.cardio),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('AKTIVITA'), findsOneWidget);
    expect(find.text('Air bike'), findsOneWidget);
    expect(find.text('Bežky'), findsOneWidget);
    expect(find.text('Švihadlo'), findsOneWidget);

    await tester.tap(find.text('Bežky'));
    await tester.pump();
    await tester.tap(find.text('NASTAV'));
    await tester.pumpAndSettle();

    expect(chosen?.modality, CardioModality.crossCountry);
    expect(chosen?.rounds, 8);
  });
}
