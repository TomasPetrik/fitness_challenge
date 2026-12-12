import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/paywall_page.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final List<CatalogProduct> _sampleCatalog = <CatalogProduct>[
  const CatalogProduct(
    id: 'plan-1',
    name: 'Beginner',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€29.00',
    includesPremium: true,
    subtitle: 'First reps',
    priceSuffix: '/ one-time',
  ),
  const CatalogProduct(
    id: 'sub-month',
    name: 'Premium monthly',
    productKind: CatalogProduct.kindSubscription,
    priceLabel: '€7.99',
    includesPremium: true,
    subscriptionPeriod: 'month',
    priceSuffix: '/ month',
  ),
  const CatalogProduct(
    id: 'sub-year',
    name: 'Premium yearly',
    productKind: CatalogProduct.kindSubscription,
    priceLabel: '€39.99',
    includesPremium: true,
    subscriptionPeriod: 'year',
    priceSuffix: '/ year',
    featured: true,
  ),
];

Widget _paywallHost({
  required Locale locale,
  required Widget child,
  List<CatalogProduct>? catalog,
}) {
  return ProviderScope(
    overrides: [
      catalogProductsProvider.overrideWith(
        (Ref ref) async => catalog ?? _sampleCatalog,
      ),
    ],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: child,
    ),
  );
}

void main() {
  testWidgets('paywall shows catalog benefits and subscription prices', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _paywallHost(locale: const Locale('en'), child: const PaywallPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('No ads'), findsNothing);
    expect(find.text('Full training history'), findsOneWidget);
    expect(find.text('Training library with your own parameters'), findsOneWidget);
    expect(find.text('€7.99'), findsOneWidget);
    expect(find.text('€39.99'), findsOneWidget);
    expect(find.text('€99.00'), findsNothing);
    expect(find.text('TRAINING PLANS'), findsOneWidget);
    expect(find.text('SUBSCRIPTION'), findsOneWidget);
    expect(find.text('Already purchased on the web?'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);

    await tester.tap(find.text('CONTINUE'));
    await tester.pump();
    expect(find.text('In-app purchase is coming soon.'), findsOneWidget);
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
      _paywallHost(
        locale: const Locale('en'),
        child: Builder(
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
      _paywallHost(
        locale: const Locale('en'),
        child: Builder(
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
    await tester.pumpAndSettle();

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

  testWidgets('compact height keeps continue below catalog offers', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 820);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 20);
    tester.view.viewPadding = const FakeViewPadding(top: 20);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _paywallHost(locale: const Locale('en'), child: const PaywallPage()),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('€39.99'), 48);
    await tester.pump();

    final double offerBottom = tester.getRect(find.text('€39.99')).bottom;
    final double continueTop = tester.getRect(find.text('CONTINUE')).top;
    expect(offerBottom, lessThan(continueTop));
    expect(find.text('No ads'), findsNothing);
    expect(tester.getSize(find.text('Skip')).height, lessThan(20));
  });
}

double _skipAlpha(WidgetTester tester) {
  return tester.widget<Text>(find.text('Skip')).style!.color!.a;
}