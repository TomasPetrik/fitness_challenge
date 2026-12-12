import 'dart:async';
import 'dart:io';

import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/data/store_billing.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

final storeBillingProvider = Provider<StoreBilling>((Ref ref) {
  return StoreBilling();
});

final storePurchaseServiceProvider = Provider<StorePurchaseService>((Ref ref) {
  final StorePurchaseService service = StorePurchaseService(ref);
  service.attach();
  ref.onDispose(service.dispose);
  return service;
});

class StorePurchaseService {
  StorePurchaseService(this._ref);

  final Ref _ref;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Completer<void>? _purchaseWaiter;
  String? _pendingCatalogProductId;

  void attach() {
    _subscription ??= _ref
        .read(storeBillingProvider)
        .purchaseStream
        .listen(_onPurchaseUpdates);
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  bool get supportsStorePurchase {
    if (kIsWeb) {
      return false;
    }
    return Platform.isAndroid;
  }

  Future<void> buy(CatalogProduct product) async {
    if (!supportsStorePurchase) {
      throw const StorePurchaseException('platform');
    }
    final String? storeId = product.storeProductId(android: Platform.isAndroid);
    if (storeId == null) {
      throw const StorePurchaseException('no_sku');
    }
    final StoreBilling billing = _ref.read(storeBillingProvider);
    if (!await billing.isAvailable()) {
      throw const StorePurchaseException('unavailable');
    }
    final ProductDetails details = await billing.requireDetails(storeId);
    final Completer<void> waiter = Completer<void>();
    _purchaseWaiter = waiter;
    _pendingCatalogProductId = product.id;
    try {
      await billing.buy(details);
      await waiter.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          throw const StorePurchaseException('timeout');
        },
      );
    } finally {
      if (identical(_purchaseWaiter, waiter)) {
        _purchaseWaiter = null;
        _pendingCatalogProductId = null;
      }
    }
  }

  Future<void> restore() async {
    if (!supportsStorePurchase) {
      throw const StorePurchaseException('platform');
    }
    final StoreBilling billing = _ref.read(storeBillingProvider);
    if (!await billing.isAvailable()) {
      throw const StorePurchaseException('unavailable');
    }
    final Completer<void> waiter = Completer<void>();
    _purchaseWaiter = waiter;
    _pendingCatalogProductId = null;
    try {
      await billing.restorePurchases();
      await waiter.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () {
          throw const StorePurchaseException('timeout');
        },
      );
    } finally {
      if (identical(_purchaseWaiter, waiter)) {
        _purchaseWaiter = null;
      }
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final PurchaseDetails purchase in purchases) {
      await _handlePurchase(purchase);
    }
  }

  Future<void> _handlePurchase(PurchaseDetails purchase) async {
    if (purchase.status == PurchaseStatus.pending) {
      return;
    }
    final Completer<void>? waiter = _purchaseWaiter;
    if (purchase.status == PurchaseStatus.error) {
      waiter?.completeError(
        StorePurchaseException(
          purchase.error?.message ?? 'error',
        ),
      );
      return;
    }
    if (purchase.status == PurchaseStatus.canceled) {
      waiter?.completeError(const StorePurchaseException('canceled'));
      return;
    }
    if (purchase.status != PurchaseStatus.purchased &&
        purchase.status != PurchaseStatus.restored) {
      return;
    }
    try {
      if (!Platform.isAndroid) {
        throw const StorePurchaseException('platform');
      }
      final String? catalogId = _catalogIdForPurchase(purchase);
      if (catalogId == null) {
        throw const StorePurchaseException('unknown_product');
      }
      final String token = purchase.verificationData.serverVerificationData;
      if (token.isEmpty) {
        throw const StorePurchaseException('no_token');
      }
      await _ref.read(accountApiProvider).verifyGooglePurchase(
        catalogProductId: catalogId,
        purchaseToken: token,
      );
      await _ref.read(storeBillingProvider).complete(purchase);
      await _ref.read(accountControllerProvider.notifier).refresh();
      waiter?.complete();
    } on Object catch (error, stack) {
      waiter?.completeError(error, stack);
    }
  }

  String? _catalogIdForPurchase(PurchaseDetails purchase) {
    final String? pending = _pendingCatalogProductId;
    if (pending != null && pending.isNotEmpty) {
      return pending;
    }
    final List<CatalogProduct> catalog =
        _ref.read(catalogProductsProvider).asData?.value ?? <CatalogProduct>[];
    for (final CatalogProduct item in catalog) {
      if (item.googleProductId == purchase.productID) {
        return item.id;
      }
    }
    return null;
  }
}

class StorePurchaseException implements Exception {
  const StorePurchaseException(this.code);

  final String code;

  @override
  String toString() => 'StorePurchaseException($code)';
}