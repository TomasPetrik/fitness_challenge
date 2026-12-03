import 'package:fitness_challenge/app/keyboard_dismiss.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/exercise_reps_form.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tapping outside a rep field closes the number keyboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_repsForm());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('Repetitions'));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('leaving the rep form closes the number keyboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_repsForm());
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.pumpWidget(_host(const Scaffold(body: Text('gone'))));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('gone'), findsOneWidget);
  });

  testWidgets('the iOS number pad has a Done control that closes it', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);

    await tester.pumpWidget(
      _host(
        const Scaffold(
          body: Column(children: <Widget>[TextField(), Text('outside')]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DONE'), findsOneWidget);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('DONE'));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('tapping the page closes the keyboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Scaffold(
          body: Column(children: <Widget>[TextField(), Text('session')]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('session'));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
  });
}

Widget _repsForm() {
  return _host(
    Scaffold(body: ExerciseRepsForm(exerciseCount: 1, onSave: (_) async {})),
  );
}

Widget _host(Widget home) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
    builder: (BuildContext context, Widget? child) {
      return KeyboardDismiss(child: child ?? const SizedBox.shrink());
    },
    home: home,
  );
}
