import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Thin wrapper over the platform in-app purchase plugin.
class StoreBilling {
  StoreBilling({InAppPurchase? iap}) : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;

  Stream<List<PurchaseDetails>> get purchaseStream => _iap.purchaseStream;

  Future<bool> isAvailable() => _iap.isAvailable();

  Future<ProductDetails> requireDetails(String storeProductId) async {
    final ProductDetailsResponse response = await _iap.queryProductDetails(
      <String>{storeProductId},
    );
    if (response.error != null) {
      throw response.error!;
    }
    for (final ProductDetails details in response.productDetails) {
      if (details.id == storeProductId) {
        return details;
      }
    }
    throw StateError('product $storeProductId not found in store');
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
