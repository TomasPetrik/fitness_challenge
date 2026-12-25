import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/paywall_page.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/features/premium/store_prices_provider.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

final List<CatalogProduct> _sampleCatalog = <CatalogProduct>[
  const CatalogProduct(
    id: 'plan-1',
    name: 'Začiatočník',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€1.11',
    includesPremium: true,
    subtitle: 'First reps',
    priceSuffix: '/ one-time',
  ),
  const CatalogProduct(
    id: 'plan-2',
    name: 'Pokročilý',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€1.11',
    includesPremium: true,
    priceSuffix: '/ one-time',
    featured: true,
  ),
  const CatalogProduct(
    id: 'plan-3',
    name: 'Profesionál',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€1.11',
    includesPremium: true,
    priceSuffix: '/ one-time',
  ),
  const CatalogProduct(
    id: 'sub-month',
    name: 'Premium mesačne',
    productKind: CatalogProduct.kindSubscription,
    priceLabel: '€1.11',
    includesPremium: true,
    subscriptionPeriod: 'month',
    priceSuffix: '/ month',
  ),
  const CatalogProduct(
    id: 'sub-year',
    name: 'Premium ročne',
    productKind: CatalogProduct.kindSubscription,
    priceLabel: '€1.11',
    includesPremium: true,
    subscriptionPeriod: 'year',
    priceSuffix: '/ year',
    featured: true,
  ),
];

ProductDetails _store(String price, double rawPrice, {String code = 'EUR'}) {
  return ProductDetails(
    id: price,
    title: '',
    description: '',
    price: price,
    rawPrice: rawPrice,
    currencyCode: code,
    currencySymbol: '€',
  );
}

final Map<String, ProductDetails> _samplePrices = <String, ProductDetails>{
  'plan-1': _store('€44.00', 44),
  'plan-2': _store('€49.99', 49.99),
  'plan-3': _store('€69.99', 69.99),
  'sub-month': _store('€7.99', 7.99),
  'sub-year': _store('€39.99', 39.99),
};

const String _upsell =
    'For €4.01 more, you get the Beginner program and Premium for life.';

class _FakeAccount extends AccountController {
  _FakeAccount(this._session);

  final AccountSession? _session;

  @override
  Future<AccountSession?> build() async => _session;
}

class _FakeCatalog extends CatalogProductsController {
  _FakeCatalog(this.products);

  final List<CatalogProduct> products;

  @override
  Future<List<CatalogProduct>> build() async => products;
}

/// First start: nothing cached yet and the network answer is on its way.
class _SlowCatalog extends CatalogProductsController {
  _SlowCatalog(this.response);

  final Future<List<CatalogProduct>> response;

  @override
  Future<List<CatalogProduct>> build() async => <CatalogProduct>[];

  @override
  Future<void> refreshForStorefront() async {
    state = AsyncData<List<CatalogProduct>>(await response);
  }
}

Widget _paywallHost({
  required Locale locale,
  required Widget child,
  List<CatalogProduct>? catalog,
  Map<String, ProductDetails>? prices,
  AccountSession? session,
  CatalogProductsController Function()? controller,
  Future<Map<String, ProductDetails>>? pendingPrices,
}) {
  return ProviderScope(
    overrides: [
      catalogProductsProvider.overrideWith(
        controller ?? () => _FakeCatalog(catalog ?? _sampleCatalog),
      ),
      storePricesProvider.overrideWith(
        (Ref ref) => pendingPrices ?? Future.value(prices ?? _samplePrices),
      ),
      accountControllerProvider.overrideWith(() => _FakeAccount(session)),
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
    expect(find.text('€1.11'), findsNothing);
    _expectOnScreen(tester, '€44.00');
    _expectOnScreen(tester, '€49.99');
    _expectOnScreen(tester, '€69.99');
    _expectOnScreen(tester, 'BEGINNER');
    _expectOnScreen(tester, 'ADVANCED');
    _expectOnScreen(tester, 'PRO');
    expect(find.text('ZAČIATOČNÍK'), findsNothing);
    _expectOnScreen(tester, 'MONTHLY');
    _expectOnScreen(tester, 'YEARLY');
    expect(find.text('PREMIUM'), findsNWidgets(2));
    _expectOnScreen(tester, '€7.99');
    _expectOnScreen(tester, '€39.99');
    expect(find.text('TRAINING PROGRAMS'), findsOneWidget);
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
    expect(find.text('TRÉNINGOVÉ PROGRAMY'), findsOneWidget);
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
    expect(find.text('TRAINING PROGRAMS'), findsNothing);
    expect(find.text('BEGINNER'), findsNothing);

    await tester.tap(find.text('ROČNE'));
    await tester.pumpAndSettle();
    expect(
      find.text('Za €4.01 navyše máš program Začiatočník a Premium natrvalo.'),
      findsOneWidget,
    );
  });

  testWidgets('an offer without a store price is unavailable and not sold', (
    WidgetTester tester,
  ) async {
    await _pumpTall(
      tester,
      prices: <String, ProductDetails>{..._samplePrices}..remove('plan-1'),
    );

    expect(find.text('Unavailable'), findsOneWidget);
    expect(find.text('€1.11'), findsNothing);
    expect(_continueEnabled(tester), isFalse, reason: 'plan-1 is selected');

    await tester.tap(find.text('ADVANCED'));
    await tester.pumpAndSettle();
    expect(_continueEnabled(tester), isTrue);

    await tester.tap(find.text('BEGINNER'));
    await tester.pumpAndSettle();
    expect(_continueEnabled(tester), isFalse);
  });

  testWidgets('nothing can be bought when the store returns no prices', (
    WidgetTester tester,
  ) async {
    await _pumpTall(tester, prices: const <String, ProductDetails>{});

    expect(find.text('Unavailable'), findsNWidgets(5));
    for (final String title in <String>['BEGINNER', 'MONTHLY', 'YEARLY']) {
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(_continueEnabled(tester), isFalse);
      expect(find.textContaining('Premium for life').hitTestable(), findsNothing);
    }
  });

  testWidgets('yearly upsell shows the difference and only selects the plan', (
    WidgetTester tester,
  ) async {
    await _pumpTall(tester);
    expect(find.text(_upsell).hitTestable(), findsNothing);

    await tester.tap(find.text('MONTHLY'));
    await tester.pumpAndSettle();
    expect(find.text(_upsell).hitTestable(), findsNothing);

    await tester.tap(find.text('YEARLY'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text(_upsell)).top,
      greaterThan(tester.getRect(find.text('€39.99')).bottom),
    );
    expect(_selectedTitles(tester), <String>['YEARLY']);

    await tester.tap(find.text(_upsell));
    await tester.pumpAndSettle();
    expect(_selectedTitles(tester), <String>['BEGINNER']);
    expect(find.text(_upsell).hitTestable(), findsNothing);
    expect(
      find.byType(SnackBar),
      findsNothing,
      reason: 'starting a purchase here would report a missing store',
    );
  });

  testWidgets('yearly upsell is hidden when it does not apply', (
    WidgetTester tester,
  ) async {
    Future<void> expectHidden({
      ProductDetails? plan,
      AccountSession? session,
    }) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpTall(
        tester,
        session: session,
        prices: <String, ProductDetails>{
          ..._samplePrices,
          'plan-1': ?plan,
        },
      );
      await tester.tap(find.text('YEARLY'));
      await tester.pumpAndSettle();
      expect(_selectedTitles(tester), <String>['YEARLY']);
      expect(find.textContaining('Premium for life').hitTestable(), findsNothing);
    }

    await expectHidden(plan: _store('€39.99', 39.99));
    await expectHidden(plan: _store('€29.00', 29));
    await expectHidden(plan: _store(r'$44.00', 44, code: 'USD'));
    await expectHidden(
      session: _beginnerOwner,
    );
  });

  testWidgets('selecting a plan colors its name, a subscription never does', (
    WidgetTester tester,
  ) async {
    await _pumpTall(tester);
    // plan-2 and sub-year are featured in the catalog; neither is preselected.
    expect(_selectedTitles(tester), <String>['BEGINNER']);
    expect(_highlightedTitles(tester), <String>['BEGINNER']);
    for (final String title in <String>['ADVANCED', 'PRO', 'BEGINNER']) {
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(_selectedTitles(tester), <String>[title]);
      expect(_highlightedTitles(tester), <String>[title]);
    }
    await tester.tap(find.text('YEARLY'));
    await tester.pumpAndSettle();
    expect(_selectedTitles(tester), <String>['YEARLY']);
    expect(_highlightedTitles(tester), isEmpty);
  });

  testWidgets('an owned Beginner program is not preselected', (
    WidgetTester tester,
  ) async {
    await _pumpTall(tester, session: _beginnerOwner);
    expect(_selectedTitles(tester), <String>['ADVANCED']);
  });

  testWidgets('selecting yearly does not move the offers', (
    WidgetTester tester,
  ) async {
    await _pumpTall(tester);
    final List<Rect> before = _offerRects(tester);
    for (final String title in <String>['YEARLY', 'MONTHLY', 'YEARLY', 'PRO']) {
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(_offerRects(tester), before, reason: title);
    }
  });

  testWidgets('prices load behind skeletons without moving the offers', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final Completer<Map<String, ProductDetails>> prices =
        Completer<Map<String, ProductDetails>>();
    await tester.pumpWidget(
      _paywallHost(
        locale: const Locale('en'),
        pendingPrices: prices.future,
        child: const PaywallPage(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(_skeletons, findsNWidgets(5));
    expect(find.text('Unavailable'), findsNothing);
    expect(_continueEnabled(tester), isFalse);
    final List<Rect> before = _offerRects(tester);

    prices.complete(_samplePrices);
    await tester.pumpAndSettle();
    expect(_skeletons, findsNothing);
    expect(find.text('€44.00'), findsOneWidget);
    expect(_continueEnabled(tester), isTrue);
    expect(_offerRects(tester), before);
  });

  testWidgets('products load behind a skeleton in the same layout', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final Size size in const <Size>[Size(800, 1400), Size(360, 900)]) {
      tester.view.physicalSize = size;
      final Completer<List<CatalogProduct>> products =
          Completer<List<CatalogProduct>>();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _paywallHost(
          locale: const Locale('en'),
          controller: () => _SlowCatalog(products.future),
          child: const PaywallPage(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(_skeletons, findsNWidgets(5));
      expect(find.text('Could not load offers. Tap to retry.'), findsNothing);
      final double headerTop = tester
          .getRect(find.text('TRAINING PROGRAMS'))
          .top;

      products.complete(_sampleCatalog);
      await tester.pumpAndSettle();
      expect(_skeletons, findsNothing);
      expect(find.text('BEGINNER'), findsOneWidget);
      expect(
        tester.getRect(find.text('TRAINING PROGRAMS')).top,
        closeTo(headerTop, 1),
      );
    }
  });

  testWidgets('an empty catalog offers a retry after loading', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _paywallHost(
        locale: const Locale('en'),
        controller: () =>
            _SlowCatalog(Future<List<CatalogProduct>>.value(<CatalogProduct>[])),
        child: const PaywallPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load offers. Tap to retry.'), findsOneWidget);
    expect(_skeletons, findsNothing);
  });

  testWidgets('short phone fits the yearly upsell', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 20);
    tester.view.viewPadding = const FakeViewPadding(top: 20);
    addTearDown(tester.view.reset);
    for (final Locale locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _paywallHost(locale: locale, child: const PaywallPage()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('€39.99'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$locale');
      expect(find.textContaining('€4.01').hitTestable(), findsOneWidget);
      expect(
        tester.getRect(find.textContaining('€4.01')).bottom,
        lessThan(tester.getRect(find.byType(FilledButton)).top),
      );
      expect(tester.getRect(find.text('€44.00')).top, greaterThan(0));
    }
  });
}

const AccountSession _beginnerOwner = AccountSession(
  email: 'a@example.com',
  premium: true,
  programs: <PurchasedProgram>[
    PurchasedProgram(id: 'plan-1', name: 'Začiatočník'),
  ],
);

final Finder _skeletons = find.byWidgetPredicate(
  (Widget widget) => widget.runtimeType.toString() == '_SkeletonPulse',
);

List<Rect> _offerRects(WidgetTester tester) {
  return <Rect>[
    for (final String title in _titles) tester.getRect(find.text(title)),
  ];
}

Future<void> _pumpTall(
  WidgetTester tester, {
  Map<String, ProductDetails>? prices,
  AccountSession? session,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _paywallHost(
      locale: const Locale('en'),
      prices: prices,
      session: session,
      child: const PaywallPage(),
    ),
  );
  await tester.pumpAndSettle();
}

bool _continueEnabled(WidgetTester tester) {
  return tester.widget<FilledButton>(find.byType(FilledButton)).onPressed !=
      null;
}

const List<String> _titles = <String>[
  'BEGINNER',
  'ADVANCED',
  'PRO',
  'MONTHLY',
  'YEARLY',
];

/// Offers whose card has the amber border.
List<String> _selectedTitles(WidgetTester tester) {
  return _titles.where((String title) {
    final Material card = tester.widget<Material>(
      find.ancestor(of: find.text(title), matching: find.byType(Material)).first,
    );
    return (card.shape! as RoundedRectangleBorder).side.color ==
        AppPalette.dark.amber;
  }).toList();
}

/// Offers whose name is gold and whose card glows.
List<String> _highlightedTitles(WidgetTester tester) {
  return _titles.where((String title) {
    final DecoratedBox box = tester.widget<DecoratedBox>(
      find
          .ancestor(of: find.text(title), matching: find.byType(DecoratedBox))
          .first,
    );
    final bool glows = (box.decoration as BoxDecoration).boxShadow!.length == 2;
    final bool gold =
        tester.widget<Text>(find.text(title)).style!.color ==
        AppPalette.dark.gold;
    expect(gold, glows, reason: title);
    return gold;
  }).toList();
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

