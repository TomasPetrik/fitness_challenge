import 'dart:io';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_setup_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('removed exercises stay fully above the break switch', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final sheet = find.byKey(const Key('emomSetupSheet'));
    final before = tester.getSize(sheet).height;

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
    }

    expect(tester.getSize(sheet).height, before);

    final list = tester.getRect(find.byType(ReorderableListView));
    final wrap = tester.getRect(find.byType(Wrap));
    final breakTop = tester.getRect(find.text('Break between exercises')).top;
    expect(wrap.top - list.bottom, lessThan(16));
    expect(wrap.bottom, lessThanOrEqualTo(breakTop));

    const removed = <String>[
      'Squat and pull',
      'Dips',
      'Walking lunges',
      'Toes to bar',
      'Burpee press',
    ];
    for (final title in removed) {
      final chip = tester.getRect(find.widgetWithText(ActionChip, title));
      expect(chip.top, greaterThanOrEqualTo(wrap.top));
      expect(chip.bottom, lessThanOrEqualTo(wrap.bottom));
      expect(chip.height, greaterThanOrEqualTo(32));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the full standard fits without an overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_harness());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Chin-ups'), findsOneWidget);
    expect(find.text('Burpee press'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('repetitions follow the exercise in brackets and fit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final font = File('fonts/PlusJakartaSans.ttf').readAsBytesSync();
      final loader = FontLoader('Plus Jakarta Sans')
        ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
      await loader.load();
    });

    for (final language in <String>['en', 'sk', 'ru', 'ar']) {
      for (final level in StandardLevel.values) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          _harness(
            language: language,
            initial: EmomPlan(
              level: level,
              slots: <EmomSlot>[
                for (final move in level.moves)
                  EmomSlot(move: move, emoms: 5, repetitions: 12),
              ],
              exerciseBreak: Duration.zero,
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        final titles = find.textContaining('(12)');
        expect(titles, findsNWidgets(level.moves.length));
        for (final title in tester.renderObjectList<RenderParagraph>(titles)) {
          expect(
            title.didExceedMaxLines,
            isFalse,
            reason: '$language: ${title.text.toPlainText()}',
          );
        }
      }
    }
    expect(find.textContaining('×'), findsNothing);
  });
}

Widget _harness({String language = 'en', EmomPlan? initial}) {
  return MaterialApp(
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark,
    home: Builder(
      builder: (BuildContext context) {
        return FilledButton(
          onPressed: () => showEmomSetupDialog(context, initial: initial),
          child: const Text('open'),
        );
      },
    ),
  );
}
