import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Thin wrapper over the platform in-app purchase plugin.
class StoreBilling {
  StoreBilling({InAppPurchase? iap}) : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;

  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  Future<bool> isAvailable() => _iap.isAvailable();

  /// Store products by store id, in one query. Unknown ids are left out.
  ///
  /// Google Play lists a subscription once per offer. The first one wins, so
  /// the price on the paywall and the purchase always use the same offer.
  Future<Map<String, ProductDetails>> queryDetails(
    Set<String> storeProductIds,
  ) async {
    final ProductDetailsResponse response = await _iap.queryProductDetails(
      storeProductIds,
    );
    final Map<String, ProductDetails> found = <String, ProductDetails>{};
    for (final ProductDetails details in response.productDetails) {
      found.putIfAbsent(details.id, () => details);
    }
    if (found.isEmpty && response.error != null) {
      throw response.error!;
    }
    return found;
  }

  Future<ProductDetails> requireDetails(String storeProductId) async {
    final ProductDetails? details = (await queryDetails(<String>{
      storeProductId,
    }))[storeProductId];
    if (details == null) {
      throw StateError('product $storeProductId not found in store');
    }
    return details;
  }

  Future<void> buy(ProductDetails details, {String? applicationUserName}) {
    final PurchaseParam param = PurchaseParam(
      productDetails: details,
      applicationUserName: applicationUserName,
    );
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> complete(PurchaseDetails purchase) {
    return _iap.completePurchase(purchase);
  }

  Future<void> restorePurchases() {
    return _iap.restorePurchases();
  }

  /// Owned INAPP/SUBS not yet delivered through the purchase stream.
  Future<List<PurchaseDetails>> queryPastPurchases() async {
    if (!Platform.isAndroid) {
      return const <PurchaseDetails>[];
    }
    final InAppPurchaseAndroidPlatformAddition addition = _iap
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
    final QueryPurchaseDetailsResponse response = await addition
        .queryPastPurchases();
    if (response.error != null) {
      throw IAPError(
        source: response.error!.source,
        code: response.error!.code,
        message: response.error!.message,
        details: response.error!.details,
      );
    }
    return response.pastPurchases;
  }
}
