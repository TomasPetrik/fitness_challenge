import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a premium email says the app is unlocked', (
    WidgetTester tester,
  ) async {
    await _open(tester, email: 'paid@example.com', premium: true);

    expect(find.text('Premium is unlocked'), findsOneWidget);
    expect(find.text('paid@example.com'), findsOneWidget);
    expect(
      find.text('This email includes Premium. The full app is open.'),
      findsOneWidget,
    );
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Use a different email'), findsNothing);
    expect(find.text('Buy Premium'), findsNothing);
  });

  testWidgets('an email without a purchase stays signed in', (
    WidgetTester tester,
  ) async {
    await _open(tester, email: 'free@example.com', premium: false);

    expect(find.text('No Premium on this email'), findsOneWidget);
    expect(find.text('free@example.com'), findsOneWidget);
    expect(
      find.text(
        'This email has no purchase that unlocks Premium. The account stays signed in.',
      ),
      findsOneWidget,
    );
    expect(find.text('Use a different email'), findsOneWidget);
    expect(find.text('Buy Premium'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
  });
}

Future<void> _open(
  WidgetTester tester, {
  required String email,
  required bool premium,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (BuildContext context) {
          return TextButton(
            onPressed: () async {
              await showUnlockResultDialog(
                context,
                email: email,
                premium: premium,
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
}
