import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/paywall_page.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('paywall shows the three prices and premium lines', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: const PaywallPage(),
      ),
    );

    expect(find.text('No ads'), findsOneWidget);
    expect(find.text('Full training history'), findsOneWidget);
    expect(
      find.text('Charts and statistics of performance improvement'),
      findsOneWidget,
    );
    expect(find.text('All training types unlocked'), findsOneWidget);
    expect(find.text('€7.99'), findsOneWidget);
    expect(find.text('€39.00'), findsOneWidget);
    expect(find.text('€99.00'), findsOneWidget);
    expect(find.text('MONTHLY'), findsOneWidget);
    expect(find.text('YEARLY'), findsOneWidget);
    expect(find.text('LIFETIME'), findsOneWidget);

    await tester.tap(find.text('MONTHLY'));
    await tester.pump();
    await tester.tap(find.text('CONTINUE'));
    await tester.pump();
    expect(find.text('€7.99'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(_skipAlpha(tester), greaterThan(0.6));
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('skip and close wait five seconds, then leave the screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: Builder(
          builder: (BuildContext context) {
            return TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  PageRouteBuilder<void>(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, _, _) =>
                        const PaywallPage(delayClose: true),
                  ),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();

    expect(find.text('Skip'), findsOneWidget);
    expect(_skipAlpha(tester), lessThan(0.5));
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );

    await tester.pump(const Duration(milliseconds: 2500));
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      closeTo(0.5, 0.05),
    );
    expect(_skipAlpha(tester), lessThan(0.5));
    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(find.text('PREMIUM'), findsOneWidget);

    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(find.text('PREMIUM'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text('Skip'), findsOneWidget);
    expect(_skipAlpha(tester), greaterThan(0.6));
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a later paywall closes without waiting', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: Builder(
          builder: (BuildContext context) {
            return TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  PageRouteBuilder<void>(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, _, _) => const PaywallPage(),
                  ),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();

    expect(_skipAlpha(tester), greaterThan(0.6));
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      1,
    );

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('lifetime stays above continue on an iPhone 6s', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 20);
    tester.view.viewPadding = const FakeViewPadding(top: 20);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sk'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: const PaywallPage(),
      ),
    );

    final double lifetimeBottom = tester.getRect(find.text('€99.00')).bottom;
    final double continueTop = tester.getRect(find.text('POKRAČOVAŤ')).top;
    expect(lifetimeBottom, lessThan(continueTop));
    expect(
      tester.getRect(find.text('PREMIUM')).top,
      lessThan(tester.getRect(find.text('Žiadne reklamy')).top),
    );
    expect(tester.getSize(find.text('Preskočiť')).height, lessThan(20));
  });
}

double _skipAlpha(WidgetTester tester) {
  return tester.widget<Text>(find.text('Skip')).style!.color!.a;
}
