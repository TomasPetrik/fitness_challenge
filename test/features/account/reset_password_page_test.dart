import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a reset link without a token explains that it is used up', (
    WidgetTester tester,
  ) async {
    await _pump(tester, '');

    expect(
      find.text(
        'This reset link is no longer valid. Request a new one in the app.',
      ),
      findsOneWidget,
    );
    expect(find.text('Save password'), findsNothing);
  });

  testWidgets('a reset link with a token asks for the new password', (
    WidgetTester tester,
  ) async {
    await _pump(tester, 'token');

    expect(
      find.text('Choose a new password for this account. The link works once.'),
      findsOneWidget,
    );
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
    expect(find.text('Save password'), findsOneWidget);
  });
}

Future<void> _pump(WidgetTester tester, String token) {
  return tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: ResetPasswordPage(token: token),
      ),
    ),
  );
}
