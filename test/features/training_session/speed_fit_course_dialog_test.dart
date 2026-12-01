import 'package:fitness_challenge/features/training_session/presentation/widgets/speed_fit_course_dialog.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the course dialog shows the guide and the steps', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (BuildContext context) {
            return Scaffold(
              body: TextButton(
                onPressed: () => showSpeedFitCourseDialog(context),
                child: const Text('open'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.text('Do these 3 exercises as fast as possible.'),
      findsOneWidget,
    );
    expect(
      find.image(const AssetImage(SpeedFitCourseDialog.guide)),
      findsOneWidget,
    );
    expect(find.textContaining('holding dumbbells'), findsOneWidget);
    expect(find.textContaining('press stop'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);

    final close = find.text('Got it');
    await tester.ensureVisible(close);
    await tester.pumpAndSettle();
    await tester.tap(close);
    await tester.pumpAndSettle();

    expect(
      find.text('Do these 3 exercises as fast as possible.'),
      findsNothing,
    );
  });
}
