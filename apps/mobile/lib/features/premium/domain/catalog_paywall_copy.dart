import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/l10n/l10n.dart';

/// Paywall labels come from l10n, not catalog `name` / `price_suffix` (admin copy).
String catalogPaywallProductTitle(
  AppLocalizations l10n,
  CatalogProduct product,
) {
  if (product.productKind == CatalogProduct.kindSubscription) {
    return switch (product.subscriptionPeriod) {
      'month' => l10n.paywallSubscriptionMonthly,
      'year' => l10n.paywallSubscriptionYearly,
      _ => product.name,
    };
  }
  return localizedProgramTitle(
    l10n,
    productId: product.id,
    fallbackName: product.name,
  );
}

/// Plan titles follow the app language. Catalog `name` stays the admin copy.
String localizedProgramTitle(
  AppLocalizations l10n, {
  required String productId,
  required String fallbackName,
}) {
  switch (productId) {
    case kBeginnerProgramId:
      return l10n.paywallPlanBeginner;
    case kAdvancedProgramId:
      return l10n.paywallPlanAdvanced;
    case kProfessionalProgramId:
      return l10n.paywallPlanPro;
  }
  final String key = fallbackName.toLowerCase();
  if (_isBeginnerPlan(key)) {
    return l10n.paywallPlanBeginner;
  }
  if (_isAdvancedPlan(key)) {
    return l10n.paywallPlanAdvanced;
  }
  if (_isProPlan(key)) {
    return l10n.paywallPlanPro;
  }
  return fallbackName;
}

String localizedOwnedProgramTitle(
  AppLocalizations l10n,
  PurchasedProgram program,
) {
  return localizedProgramTitle(
    l10n,
    productId: program.id,
    fallbackName: program.name,
  );
}

String catalogPaywallPlanDescription(
  AppLocalizations l10n,
  CatalogProduct product,
) {
  if (product.productKind != CatalogProduct.kindPlan) {
    return '';
  }
  final String key = product.name.toLowerCase();
  if (_isBeginnerPlan(key)) {
    return l10n.paywallPlanBeginnerDescription;
  }
  if (_isAdvancedPlan(key)) {
    return l10n.paywallPlanAdvancedDescription;
  }
  if (_isProPlan(key)) {
    return l10n.paywallPlanProDescription;
  }
  return product.subtitle ?? '';
}

String catalogPaywallPeriodSuffix(
  AppLocalizations l10n,
  CatalogProduct product,
) {
  if (product.productKind == CatalogProduct.kindPlan) {
    return l10n.paywallPriceSuffixOnce;
  }
  return switch (product.subscriptionPeriod) {
    'month' => l10n.paywallPriceSuffixMonth,
    'year' => l10n.paywallPriceSuffixYear,
    _ => '',
  };
}

/// The Začiatočník plan, found the same way as its paywall title.
CatalogProduct? catalogBeginnerPlan(List<CatalogProduct> products) {
  final List<CatalogProduct> plans = products
      .where((CatalogProduct p) => p.productKind == CatalogProduct.kindPlan)
      .toList();
  for (final CatalogProduct plan in plans) {
    if (plan.id == kBeginnerProgramId) {
      return plan;
    }
  }
  for (final CatalogProduct plan in plans) {
    if (_isBeginnerPlan(plan.name.toLowerCase())) {
      return plan;
    }
  }
  return null;
}

bool _isBeginnerPlan(String key) {
  return key.contains('zač') || key.contains('zac') || key.contains('begin');
}

bool _isAdvancedPlan(String key) {
  return key.contains('pokro') ||
      key.contains('pokroc') ||
      key.contains('advanc');
}

bool _isProPlan(String key) {
  return key.contains('profes') || key.contains('professional');
}
