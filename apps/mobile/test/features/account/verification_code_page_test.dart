import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/emailed_code_inbox.dart';
import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the code only from a continue link', () {
    String? code(String link) => EmailedCodeInbox.codeFrom(Uri.parse(link));
    expect(code('https://fitness.petrixon.com/continue#code=482913'), '482913');
    expect(
      code('https://fitness.petrixon.com/continue/#code=482913'),
      '482913',
    );
    expect(code('petrikfch://continue#code=482913'), '482913');
    expect(code('https://fitness.petrixon.com/continue'), isNull);
    expect(code('https://fitness.petrixon.com/continue#code=48291'), isNull);
    expect(code('https://fitness.petrixon.com/other#code=482913'), isNull);
  });

  test('a link without an open code screen is not taken', () {
    final EmailedCodeInbox inbox = EmailedCodeInbox();
    final Uri link = Uri.parse('petrikfch://continue#code=482913');
    expect(inbox.deliver(link), isFalse);
    String? got;
    void listener(String code) => got = code;
    inbox.listen(listener);
    expect(inbox.deliver(link), isTrue);
    expect(got, '482913');
    inbox.stop(listener);
    expect(inbox.deliver(link), isFalse);
  });

  late String clipboard;
  late int reads;

  Future<void> pumpPage(WidgetTester tester) async {
    reads = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.getData') {
          reads += 1;
          return <String, dynamic>{'text': clipboard};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const VerificationCodePage(
            email: 'mara.novak@example.com',
            purpose: 'login',
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> leaveAndReturn(WidgetTester tester) async {
    for (final AppLifecycleState state in <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    await tester.pump();
  }

  TextField field(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField));

  testWidgets(
    'Android offers a code copied from the email after returning',
    (WidgetTester tester) async {
      clipboard = '482913';
      await pumpPage(tester);
      expect(field(tester).autofillHints, <String>['emailOTPCode']);
      expect(reads, 0);
      expect(find.byType(ActionChip), findsNothing);

      await leaveAndReturn(tester);
      expect(find.text('Paste code 482913'), findsOneWidget);
      expect(field(tester).controller!.text, isEmpty);

      await tester.tap(find.byType(ActionChip));
      await tester.pump();
      expect(field(tester).controller!.text, '482913');
      expect(find.byType(ActionChip), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android ignores a clipboard without a standalone six-digit code',
    (WidgetTester tester) async {
      clipboard = '+421905123456';
      await pumpPage(tester);
      await leaveAndReturn(tester);
      expect(reads, 1);
      expect(find.byType(ActionChip), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'iOS keeps the system suggestion and never reads the clipboard itself',
    (WidgetTester tester) async {
      clipboard = '482913';
      await pumpPage(tester);
      await leaveAndReturn(tester);
      expect(reads, 0);
      expect(field(tester).autofillHints, isEmpty);
      expect(find.byType(ActionChip), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
