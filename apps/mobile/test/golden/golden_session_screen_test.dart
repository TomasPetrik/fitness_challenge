import 'dart:io';

import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_screen_registry.dart';
import 'golden_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('session screens show setup, then the work view after NASTAV', (
    WidgetTester tester,
  ) async {
    final Directory sandbox =
        await tester.runAsync(
              () => Directory.systemTemp.createTemp('golden-session'),
            )
            as Directory;
    addTearDown(() async {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      if (sandbox.existsSync()) {
        sandbox.deleteSync(recursive: true);
      }
    });
    await tester.runAsync(() => seedGoldenSandbox(sandbox));
    tester.view.devicePixelRatio = 1.5;
    tester.view.physicalSize = const Size(480, 852);

    final List<GoldenShot> shots = goldenScreenRegistry();
    for (final TrainingKind kind in <TrainingKind>[
      TrainingKind.gold,
      TrainingKind.silver,
      TrainingKind.bronze,
      TrainingKind.emom,
      TrainingKind.cardio,
      TrainingKind.strength,
    ]) {
      final GoldenShot setup = shots.firstWhere(
        (GoldenShot shot) => shot.id == 'session_${kind.name}_setup',
      );
      await tester.pumpWidget(goldenTestApp(shot: setup, sandbox: sandbox));
      await tester.pump();
      await waitForGoldenSessionSetup(tester);
      expect(
        find.widgetWithText(FilledButton, goldenSetupButton),
        findsOneWidget,
        reason: setup.id,
      );

      final GoldenShot work = shots.firstWhere(
        (GoldenShot shot) => shot.id == 'session_${kind.name}',
      );
      await tester.pumpWidget(goldenTestApp(shot: work, sandbox: sandbox));
      await tester.pump();
      await waitForGoldenSessionSetup(tester);
      await confirmGoldenSessionSetup(tester);
      expect(
        find.widgetWithText(FilledButton, goldenSetupButton),
        findsNothing,
        reason: work.id,
      );
      expect(
        find.text('POLAR H10 · LIVE TELEMETRIA'),
        findsOneWidget,
        reason: work.id,
      );
      final String body = kind == TrainingKind.strength
          ? 'HOTOVÁ SÉRIA'
          : 'ŠTART';
      expect(find.text(body), findsWidgets, reason: work.id);
    }
  });
}
