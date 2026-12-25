import 'package:fitness_challenge/features/premium/data/store_billing.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/store_prices_provider.dart';
import 'package:fitness_challenge/features/premium/data/store_purchase_service.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

const List<CatalogProduct> _catalog = <CatalogProduct>[
  CatalogProduct(
    id: 'plan',
    name: 'Začiatočník',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€1.00',
    includesPremium: true,
    appleProductId: 'apple.plan',
    googleProductId: 'google_plan',
  ),
  CatalogProduct(
    id: 'year',
    name: 'Premium ročne',
    productKind: CatalogProduct.kindSubscription,
    priceLabel: '€2.00',
    includesPremium: true,
    subscriptionPeriod: 'year',
    appleProductId: 'apple.year',
    googleProductId: 'google_year',
  ),
  CatalogProduct(
    id: 'unmapped',
    name: 'Bez SKU',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€3.00',
    includesPremium: true,
  ),
];

ProductDetails _details(String id, String price, double rawPrice) {
  return ProductDetails(
    id: id,
    title: id,
    description: '',
    price: price,
    rawPrice: rawPrice,
    currencyCode: 'EUR',
    currencySymbol: '€',
  );
}

class _FakeStore extends Fake implements InAppPurchase {
  _FakeStore(this.products, {this.available = true, this.error});

  List<ProductDetails> products;
  final bool available;
  final IAPError? error;
  final List<Set<String>> queries = <Set<String>>[];

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async {
    queries.add(ids);
    return ProductDetailsResponse(
      productDetails: products,
      notFoundIDs: const <String>[],
      error: error,
    );
  }
}

class _FakeCatalog extends CatalogProductsController {
  @override
  Future<List<CatalogProduct>> build() async => _catalog;

  void refreshed() {
    state = AsyncData<List<CatalogProduct>>(<CatalogProduct>[..._catalog]);
  }
}

class _FakePurchases extends StorePurchaseService {
  _FakePurchases(super.ref);

  @override
  bool get supportsStorePurchase => true;
}

Future<Map<String, ProductDetails>> _load(
  _FakeStore store, {
  bool android = false,
}) {
  return loadStorePrices(
    billing: StoreBilling(iap: store),
    products: _catalog,
    android: android,
  );
}

void main() {
  test('App Store prices load in one query by apple_product_id', () async {
    final _FakeStore store = _FakeStore(<ProductDetails>[
      _details('apple.plan', '44,00 €', 44),
      _details('apple.year', '39,99 €', 39.99),
    ]);

    final Map<String, ProductDetails> prices = await _load(store);

    expect(store.queries, <Set<String>>[
      <String>{'apple.plan', 'apple.year'},
    ]);
    expect(prices.keys, <String>['plan', 'year']);
    expect(prices['plan']!.price, '44,00 €');
    expect(prices['year']!.price, '39,99 €');
  });

  test('Google Play prices load in one query by google_product_id', () async {
    final _FakeStore store = _FakeStore(<ProductDetails>[
      _details('google_plan', '€44.00', 44),
      _details('google_year', '€39.99', 39.99),
      _details('google_year', '€35.99', 35.99),
    ]);

    final Map<String, ProductDetails> prices = await _load(
      store,
      android: true,
    );

    expect(store.queries, <Set<String>>[
      <String>{'google_plan', 'google_year'},
    ]);
    expect(prices['plan']!.price, '€44.00');
    expect(prices['year']!.price, '€39.99');
    expect(
      await StoreBilling(iap: store).requireDetails('google_year'),
      same(prices['year']),
      reason: 'the purchase must use the offer whose price is shown',
    );
  });

  test('a product the store does not return has no price', () async {
    final Map<String, ProductDetails> prices = await _load(
      _FakeStore(<ProductDetails>[_details('apple.plan', '44,00 €', 44)]),
    );

    expect(prices.keys, <String>['plan']);
  });

  test('an unavailable store has no prices and is not queried', () async {
    final _FakeStore store = _FakeStore(
      const <ProductDetails>[],
      available: false,
    );

    expect(await _load(store), isEmpty);
    expect(store.queries, isEmpty);
  });

  test('a failed query is an error, not a catalog price', () {
    final IAPError error = IAPError(
      source: 'app_store',
      code: 'offline',
      message: 'offline',
    );

    expect(
      _load(_FakeStore(const <ProductDetails>[], error: error)),
      throwsA(same(error)),
    );
  });

  test('preloaded prices stay on screen while a refresh runs', () async {
    final _FakeStore store = _FakeStore(<ProductDetails>[
      _details('apple.plan', '44,00 €', 44),
      _details('google_plan', '44,00 €', 44),
    ]);
    final ProviderContainer container = ProviderContainer(
      overrides: [
        catalogProductsProvider.overrideWith(_FakeCatalog.new),
        storeBillingProvider.overrideWithValue(StoreBilling(iap: store)),
        storePurchaseServiceProvider.overrideWith(_FakePurchases.new),
      ],
    );
    addTearDown(container.dispose);
    // What the app does at its start.
    container.listen(storePricesProvider, (_, _) {});
    await container.read(catalogProductsProvider.future);
    await container.pump();
    await container.read(storePricesProvider.future);
    expect(container.read(storePricesProvider).value!['plan']!.rawPrice, 44);

    store.products = <ProductDetails>[
      _details('apple.plan', '49,00 €', 49),
      _details('google_plan', '49,00 €', 49),
    ];
    (container.read(catalogProductsProvider.notifier) as _FakeCatalog)
        .refreshed();
    final AsyncValue<Map<String, ProductDetails>> during = container.read(
      storePricesProvider,
    );
    expect(during.isLoading, isTrue);
    expect(during.value!['plan']!.rawPrice, 44);

    await container.read(storePricesProvider.future);
    expect(container.read(storePricesProvider).value!['plan']!.rawPrice, 49);
  });
}
