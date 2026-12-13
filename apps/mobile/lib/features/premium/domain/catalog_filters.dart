import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';

/// Training plans or subscriptions the paywall can sell.
bool catalogHasPaywallOffers(List<CatalogProduct> products) {
  return catalogTrainingPlans(products).isNotEmpty ||
      catalogSubscriptions(products).isNotEmpty;
}

Set<String> ownedProgramIds(AccountSession? session) {
  if (session == null) {
    return <String>{};
  }
  return session.programs.map((PurchasedProgram p) => p.id).toSet();
}

List<CatalogProduct> catalogTrainingPlans(List<CatalogProduct> products) {
  return products
      .where((CatalogProduct p) => p.productKind == CatalogProduct.kindPlan)
      .toList();
}

List<CatalogProduct> catalogPaywallPlans(
  List<CatalogProduct> products,
  Set<String> owned,
) {
  return products
      .where(
        (CatalogProduct p) =>
            p.productKind == CatalogProduct.kindPlan && !owned.contains(p.id),
      )
      .toList();
}

List<CatalogProduct> catalogPaywallUpgrades(
  List<CatalogProduct> products,
  Set<String> owned,
) {
  return products
      .where(
        (CatalogProduct p) =>
            p.productKind == CatalogProduct.kindUpgrade &&
            p.upgradeRequiresProductId != null &&
            owned.contains(p.upgradeRequiresProductId),
      )
      .toList();
}

List<CatalogProduct> catalogSubscriptions(List<CatalogProduct> products) {
  return products
      .where((CatalogProduct p) => p.productKind == CatalogProduct.kindSubscription)
      .toList();
}