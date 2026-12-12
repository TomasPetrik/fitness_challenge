import 'package:in_app_purchase/in_app_purchase.dart';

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

  Future<void> buy(ProductDetails details) {
    final PurchaseParam param = PurchaseParam(productDetails: details);
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> complete(PurchaseDetails purchase) {
    return _iap.completePurchase(purchase);
  }

  Future<void> restorePurchases() {
    return _iap.restorePurchases();
  }
}