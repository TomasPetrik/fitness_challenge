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
    name: 'Začiatočník',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€29.00',
    includesPremium: true,
    subtitle: 'First reps',
    priceSuffix: '/ one-time',
  ),
  const CatalogProduct(
    id: 'plan-2',
    name: 'Pokročilý',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€49.00',
    includesPremium: true,
    priceSuffix: '/ one-time',
  ),
  const CatalogProduct(
    id: 'plan-3',
    name: 'Profesionál',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€79.00',
    includesPremium: true,
    priceSuffix: '/ one-time',
  ),
  const CatalogProduct(
    id: 'sub-month',
    name: 'Premium mesačne',
    productKind: CatalogProduct.kindSubscription,
    priceLabel: '€7.99',
    includesPremium: true,
    subscriptionPeriod: 'month',
    priceSuffix: '/ month',
  ),
  const CatalogProduct(
    id: 'sub-year',
    name: 'Premium ročne',
    productKind: CatalogProduct.kindSubscription,
    priceLabel: '€39.99',
    includesPremium: true,
    subscriptionPeriod: 'year',
    priceSuffix: '/ year',
    featured: true,
  ),
];

class _FakeCatalog extends CatalogProductsController {
  _FakeCatalog(this.products);

  final List<CatalogProduct> products;

  @override
  Future<List<CatalogProduct>> build() async => products;
}

Widget _paywallHost({
  required Locale locale,
  required Widget child,
  List<CatalogProduct>? catalog,
}) {
  return ProviderScope(
    overrides: [
      catalogProductsProvider.overrideWith(
        () => _FakeCatalog(catalog ?? _sampleCatalog),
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
  testWidgets('paywall shows five products and every purchase action', (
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

    expect(find.byType(Scrollable), findsNothing);
    expect(find.text('No ads'), findsNothing);
    expect(find.text('€99.00'), findsNothing);
    _expectOnScreen(tester, 'BEGINNER');
    _expectOnScreen(tester, 'ADVANCED');
    _expectOnScreen(tester, 'PRO');
    expect(find.text('ZAČIATOČNÍK'), findsNothing);
    _expectOnScreen(tester, 'MONTHLY');
    _expectOnScreen(tester, 'YEARLY');
    expect(find.text('PREMIUM'), findsNWidgets(2));
    _expectOnScreen(tester, '€7.99');
    _expectOnScreen(tester, '€39.99');
    expect(find.text('TRAINING PLANS'), findsOneWidget);
    expect(find.text('ONE-TIME'), findsOneWidget);
    expect(find.text('TOP CHOICE'), findsNothing);
    expect(find.text('SUBSCRIPTION'), findsOneWidget);
    expect(find.text('— OR —'), findsOneWidget);
    _expectSameRow(tester, 'BEGINNER', 'ADVANCED', 'PRO');
    _expectPortraitPlanCards(tester);
    _expectSameRow(tester, 'MONTHLY', 'YEARLY');
    expect(
      tester.getCenter(find.text('MONTHLY')).dy,
      greaterThan(tester.getCenter(find.text('BEGINNER')).dy),
    );
    _expectOnScreen(tester, 'CONTINUE');
    _expectOnScreen(tester, 'ACTIVATE ACCESS');
    _expectOnScreen(tester, 'Terms of use');
    _expectOnScreen(tester, 'Privacy policy');
    expect(
      find.textContaining('Subscriptions renew automatically'),
      findsOneWidget,
    );

    await tester.tap(find.text('CONTINUE'));
    await tester.pump();
    expect(
      find.text('In-app billing is not available on this device.'),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsNothing);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('close waits five seconds, then leaves the screen', (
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

    expect(find.text('Skip'), findsNothing);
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
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(find.text('UNLOCK PREMIUM'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );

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

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('short phone keeps every offer and action on screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 20);
    tester.view.viewPadding = const FakeViewPadding(top: 20);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _paywallHost(locale: const Locale('en'), child: const PaywallPage()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(Scrollable), findsNothing);
    _expectOnScreen(tester, 'BEGINNER');
    _expectOnScreen(tester, 'ADVANCED');
    _expectOnScreen(tester, 'PRO');
    _expectOnScreen(tester, 'MONTHLY');
    _expectOnScreen(tester, 'YEARLY');
    expect(find.text('PREMIUM'), findsNWidgets(2));
    _expectOnScreen(tester, 'ONE-TIME');
    _expectOnScreen(tester, 'CONTINUE');
    _expectOnScreen(tester, 'ACTIVATE ACCESS');
    _expectOnScreen(tester, 'Terms of use');
    _expectOnScreen(tester, 'Privacy policy');
    expect(find.text('Skip'), findsNothing);
    final double offerBottom = tester.getRect(find.text('€39.99')).bottom;
    final double continueTop = tester.getRect(find.text('CONTINUE')).top;
    expect(offerBottom, lessThan(continueTop));
    expect(find.text('No ads'), findsNothing);
  });

  testWidgets('slovak locale uses slovak paywall copy throughout', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _paywallHost(locale: const Locale('sk'), child: const PaywallPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('ODOMKNI PRÉMIUM'), findsOneWidget);
    expect(find.text('TRÉNINGOVÉ PLÁNY'), findsOneWidget);
    expect(find.text('JEDNORAZOVO'), findsOneWidget);
    expect(find.text('PREDPLATNÉ'), findsOneWidget);
    expect(find.text('ZAČIATOČNÍK'), findsOneWidget);
    expect(find.text('POKROČILÝ'), findsOneWidget);
    expect(find.text('PROFÍK'), findsOneWidget);
    expect(
      find.textContaining('Ešte bez prvého čistého opakovania'),
      findsOneWidget,
    );
    expect(find.text('MESAČNE'), findsOneWidget);
    expect(find.text('ROČNE'), findsOneWidget);
    expect(find.text('PREMIUM'), findsNWidgets(2));
    expect(find.text('— ALEBO —'), findsOneWidget);
    expect(find.text('POKRAČOVAŤ'), findsOneWidget);
    expect(find.text('AKTIVOVAŤ PRÍSTUP'), findsOneWidget);
    expect(find.text('Obchodné podmienky'), findsOneWidget);
    expect(find.text('CONTINUE'), findsNothing);
    expect(find.text('TRAINING PLANS'), findsNothing);
    expect(find.text('BEGINNER'), findsNothing);
  });
}

void _expectOnScreen(WidgetTester tester, String text) {
  expect(find.text(text), findsOneWidget);
  final Rect rect = tester.getRect(find.text(text));
  final Size size = tester.view.physicalSize / tester.view.devicePixelRatio;
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.left, greaterThanOrEqualTo(0));
  expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
  expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
}

void _expectPortraitPlanCards(WidgetTester tester) {
  final Finder aspects = find.byType(AspectRatio);
  expect(aspects, findsNWidgets(3));
  final List<double> widths = <double>[];
  for (final Element element in aspects.evaluate()) {
    final Rect rect = tester.getRect(
      find.byElementPredicate((Element e) => e == element),
    );
    expect(rect.height, greaterThan(rect.width * 1.15));
    widths.add(rect.width);
  }
  expect(widths[0], closeTo(widths[1], 1));
  expect(widths[1], closeTo(widths[2], 1));
}

void _expectSameRow(WidgetTester tester, String a, String b, [String? c]) {
  final double y = tester.getCenter(find.text(a)).dy;
  expect(tester.getCenter(find.text(b)).dy, closeTo(y, 1));
  if (c != null) {
    expect(tester.getCenter(find.text(c)).dy, closeTo(y, 1));
  }
}

