import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/standards/presentation/pages/standards_page.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('each standard shows its six exercises', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: const Scaffold(body: StandardsExerciseList()),
      ),
    );
    await tester.pump();

    expect(find.text('GOLD'), findsOneWidget);
    expect(find.text('SILVER'), findsOneWidget);
    expect(find.text('BRONZE'), findsOneWidget);
    expect(find.text('SPEED FIT'), findsOneWidget);
    expect(find.textContaining('1  Chin-ups'), findsNWidgets(2));
    expect(find.textContaining('2  Squat and pull'), findsOneWidget);
    expect(find.textContaining('3  Dips'), findsOneWidget);
    expect(find.textContaining('Squat and pull'), findsOneWidget);
    await tester.tap(find.textContaining('Squat and pull'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.textContaining('pull the kettlebell to the chest'),
      findsOneWidget,
    );
    expect(find.textContaining('Lying pull-ups'), findsOneWidget);
    expect(find.textContaining('Kettlebell squat'), findsOneWidget);
  });
}
