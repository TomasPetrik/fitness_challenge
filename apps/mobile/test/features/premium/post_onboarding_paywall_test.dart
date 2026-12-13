import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const CatalogProduct plan = CatalogProduct(
    id: 'plan-1',
    name: 'Plan',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€1.00',
    includesPremium: true,
  );

  test('post-onboarding paywall waits for loaded offers', () {
    expect(
      shouldOpenPostOnboardingPaywall(const AsyncLoading<List<CatalogProduct>>()),
      isFalse,
    );
    expect(
      shouldOpenPostOnboardingPaywall(
        AsyncError<List<CatalogProduct>>(Exception(), StackTrace.empty),
      ),
      isFalse,
    );
    expect(
      shouldOpenPostOnboardingPaywall(const AsyncData<List<CatalogProduct>>([])),
      isFalse,
    );
    expect(
      shouldOpenPostOnboardingPaywall(
        const AsyncData<List<CatalogProduct>>(<CatalogProduct>[plan]),
      ),
      isTrue,
    );
  });
}