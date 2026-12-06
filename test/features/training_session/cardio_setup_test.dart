import 'dart:io';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/cardio_setup_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the sprint and 30-minute ladders count only whole windows', () {
    const sprint = CardioIntervals(
      work: Duration(seconds: 10),
      window: Duration(minutes: 2),
      modality: CardioModality.airBike,
    );
    expect(sprint.roundsIn(CardioSetup.sprintBlock), 7);
    expect(sprint.rest, const Duration(seconds: 110));

    const shortest = CardioIntervals(
      work: CardioSetup.sprintWork,
      window: Duration(minutes: 1),
      modality: CardioModality.airBike,
    );
    expect(CardioSetup.sprintWindows.first, 60);
    expect(CardioSetup.sprintWindows.last, 180);
    expect(shortest.roundsIn(CardioSetup.sprintBlock), 15);
    expect(shortest.rest, const Duration(seconds: 50));
    expect(CardioSetup.standard().sprint.rounds, 5);
    expect(CardioSetup.standard().length, const Duration(minutes: 15));

    final chosen = CardioSetup.tryParse(<String, Object?>{
      'mode': 'sprint',
      'sprint': <String, Object?>{
        'workSeconds': 10,
        'windowSeconds': 180,
        'modality': 'airBike',
        'rounds': 8,
      },
      'steady': <String, Object?>{
        'workSeconds': 15,
        'windowSeconds': 180,
        'modality': 'airBike',
      },
      'zone2': <String, Object?>{'minutes': 45, 'modality': 'airBike'},
    });
    expect(chosen?.sprint.rounds, 8);
    expect(chosen?.length, const Duration(minutes: 24));

    const steady = CardioIntervals(
      work: Duration(seconds: 30),
      window: Duration(minutes: 2),
      modality: CardioModality.rowing,
    );
    expect(steady.roundsIn(CardioSetup.steadyBlock), 15);
    expect(
      steady.lengthIn(CardioSetup.steadyBlock),
      const Duration(minutes: 30),
    );
  });

  test('each cardio type is stored on its own', () async {
    final directory = await Directory.systemTemp.createTemp('cardio_plan');
    addTearDown(() => directory.delete(recursive: true));
    final store = CardioPlanStore(() async => directory);
    final setup = CardioSetup.standard().copyWith(mode: CardioMode.zone2);

    expect(await store.load(), isNull);
    await store.save(setup);

    final loaded = await store.load();
    expect(loaded?.mode, CardioMode.zone2);
    expect(loaded?.sprint.work, const Duration(seconds: 10));
    expect(loaded?.zone.minutes, 45);
  });

  testWidgets('the three types keep their own settings', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    CardioSetup? chosen;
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
                chosen = await showCardioSetupDialog(context);
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('NASTAV KARDIO'), findsOneWidget);
    expect(find.text('15:00'), findsOneWidget);
    final double height = tester.getSize(find.byType(Dialog)).height;
    expect(find.text('ŠPRINT'), findsOneWidget);
    expect(find.text('TEMPO'), findsOneWidget);
    expect(find.text('2. ZÓNA'), findsOneWidget);
    expect(find.text('02:50'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('s'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    await tester.tap(find.byKey(const Key('window-decrease')));
    await tester.pump();
    expect(find.text('13:45'), findsOneWidget);
    expect(find.text('02:35'), findsOneWidget);

    await tester.tap(find.byKey(const Key('rounds-increase')));
    await tester.pump();
    expect(find.text('6'), findsOneWidget);
    expect(find.text('16:30'), findsOneWidget);

    await tester.tap(find.text('TEMPO'));
    await tester.pump();
    expect(find.text('30:00'), findsOneWidget);
    expect(tester.getSize(find.byType(Dialog)).height, height);
    expect(find.text('02:45'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('s'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);

    await tester.tap(find.byKey(const Key('steady-rounds-increase')));
    await tester.pump();
    expect(find.text('33:00'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);

    await tester.tap(find.text('2. ZÓNA'));
    await tester.pump();
    expect(find.text('45:00'), findsNWidgets(2));
    expect(tester.getSize(find.byType(Dialog)).height, height);
    expect(find.textContaining('druhej srdcovej zóne'), findsOneWidget);

    await tester.tap(find.text('ŠPRINT'));
    await tester.pump();
    expect(find.text('16:30'), findsOneWidget);
    expect(tester.getSize(find.byType(Dialog)).height, height);

    await tester.tap(find.text('Veslovanie'));
    await tester.pump();
    await tester.tap(find.text('NASTAV'));
    await tester.pumpAndSettle();

    expect(chosen?.mode, CardioMode.sprint);
    expect(chosen?.sprint.window, const Duration(minutes: 2, seconds: 45));
    expect(chosen?.sprint.rounds, 6);
    expect(chosen?.steady.rounds, 11);
    expect(chosen?.sprint.modality, CardioModality.rowing);
    expect(chosen?.steady.modality, CardioModality.airBike);
    expect(chosen?.zone.minutes, 45);
  });
}
