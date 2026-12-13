import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_setup_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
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
}

Widget _harness() {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark,
    home: Builder(
      builder: (BuildContext context) {
        return FilledButton(
          onPressed: () => showEmomSetupDialog(context),
          child: const Text('open'),
        );
      },
    ),
  );
}
