import 'dart:async';
import 'dart:io';

import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/data/store_billing.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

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
    return Platform.isAndroid || Platform.isIOS;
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
      await billing.buy(details, applicationUserName: _accountToken());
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

  /// Store refused a new charge because the SKU is already owned — sync and verify.
  Future<void> recoverOwned(CatalogProduct product) {
    return restore(catalogProductId: product.id);
  }

  /// Re-verify store purchases. Access is granted only after the server confirms them.
  Future<void> restore({String? catalogProductId}) async {
    if (!supportsStorePurchase) {
      throw const StorePurchaseException('platform');
    }
    final StoreBilling billing = _ref.read(storeBillingProvider);
    if (!await billing.isAvailable()) {
      throw const StorePurchaseException('unavailable');
    }
    final Completer<void> waiter = Completer<void>();
    _purchaseWaiter = waiter;
    _pendingCatalogProductId = catalogProductId;
    String? storeProductId;
    if (catalogProductId != null) {
      final List<CatalogProduct> catalog = await _ref
          .read(catalogProductsProvider.notifier)
          .waitForCatalog();
      for (final CatalogProduct item in catalog) {
        if (item.id == catalogProductId) {
          storeProductId = item.storeProductId(android: Platform.isAndroid);
          break;
        }
      }
    }
    try {
      final bool synced = await _syncPastPurchases(
        storeProductId: storeProductId,
      );
      if (!synced) {
        await billing.restorePurchases();
        await waiter.future.timeout(
          const Duration(seconds: 45),
          onTimeout: () {
            throw const StorePurchaseException('already_owned_sync');
          },
        );
      } else if (!waiter.isCompleted) {
        waiter.complete();
      }
    } finally {
      if (identical(_purchaseWaiter, waiter)) {
        _purchaseWaiter = null;
        _pendingCatalogProductId = null;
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
      if (isAlreadyOwnedStoreSignal(
        code: purchase.error?.code,
        message: purchase.error?.message,
      )) {
        if (waiter != null && !waiter.isCompleted) {
          final bool synced = await _syncPastPurchases(
            storeProductId: purchase.productID,
          );
          if (!waiter.isCompleted) {
            if (synced) {
              waiter.complete();
            } else {
              waiter.completeError(
                const StorePurchaseException('already_owned_sync'),
              );
            }
          }
        }
        return;
      }
      if (waiter != null && !waiter.isCompleted) {
        waiter.completeError(
          StorePurchaseException(
            purchase.error?.message ?? 'error',
          ),
        );
      }
      return;
    }
    if (purchase.status == PurchaseStatus.canceled) {
      if (waiter != null && !waiter.isCompleted) {
        waiter.completeError(const StorePurchaseException('canceled'));
      }
      return;
    }
    if (purchase.status != PurchaseStatus.purchased &&
        purchase.status != PurchaseStatus.restored) {
      return;
    }
    final bool ok = await _deliverPurchase(
      purchase,
      waiter: waiter,
      failWaiterOnError: true,
    );
    if (!ok && waiter != null && !waiter.isCompleted) {
      waiter.completeError(const StorePurchaseException('verify_failed'));
    }
  }

  Future<bool> _syncPastPurchases({String? storeProductId}) async {
    if (Platform.isIOS) {
      return false;
    }
    final StoreBilling billing = _ref.read(storeBillingProvider);
    final List<PurchaseDetails> past = await billing.queryPastPurchases();
    var sawCandidate = false;
    for (final PurchaseDetails purchase in past) {
      if (storeProductId != null && purchase.productID != storeProductId) {
        continue;
      }
      if (purchase.status == PurchaseStatus.error &&
          isAlreadyOwnedStoreSignal(
            code: purchase.error?.code,
            message: purchase.error?.message,
          )) {
        continue;
      }
      sawCandidate = true;
      purchase.status = PurchaseStatus.restored;
      final bool ok = await _deliverPurchase(
        purchase,
        waiter: _purchaseWaiter,
        failWaiterOnError: false,
      );
      if (ok) {
        return true;
      }
    }
    return sawCandidate && _purchaseWaiter?.isCompleted == true;
  }

  Future<bool> _deliverPurchase(
    PurchaseDetails purchase, {
    Completer<void>? waiter,
    required bool failWaiterOnError,
  }) async {
    try {
      if (!Platform.isAndroid && !Platform.isIOS) {
        throw const StorePurchaseException('platform');
      }
      final String? catalogId = _catalogIdForPurchase(purchase);
      if (catalogId == null) {
        throw const StorePurchaseException('unknown_product');
      }
      final String token = _purchaseToken(purchase);
      if (token.isEmpty) {
        throw const StorePurchaseException('no_token');
      }
      if (Platform.isIOS) {
        await _ref.read(accountApiProvider).verifyApplePurchase(
          catalogProductId: catalogId,
          signedTransaction: token,
        );
      } else {
        await _ref.read(accountApiProvider).verifyGooglePurchase(
          catalogProductId: catalogId,
          purchaseToken: token,
        );
      }
      try {
        await _ref.read(storeBillingProvider).complete(purchase);
      } on Object {
        // Item may already be acknowledged after a prior verify.
      }
      await _ref
          .read(accountControllerProvider.notifier)
          .refresh(force: true);
      if (waiter != null && !waiter.isCompleted) {
        waiter.complete();
      }
      return true;
    } on AuthFailure catch (error, stack) {
      if (waiter != null && !waiter.isCompleted) {
        waiter.completeError(error, stack);
      }
      rethrow;
    } on Object catch (error, stack) {
      if (failWaiterOnError && waiter != null && !waiter.isCompleted) {
        waiter.completeError(error, stack);
      }
      return false;
    }
  }

  String _purchaseToken(PurchaseDetails purchase) {
    if (Platform.isAndroid && purchase is GooglePlayPurchaseDetails) {
      final String fromClient =
          purchase.billingClientPurchase.purchaseToken.trim();
      if (fromClient.isNotEmpty) {
        return fromClient;
      }
    }
    return purchase.verificationData.serverVerificationData.trim();
  }

  String? _catalogIdForPurchase(PurchaseDetails purchase) {
    final String? pending = _pendingCatalogProductId;
    if (pending != null && pending.isNotEmpty) {
      return pending;
    }
    final List<CatalogProduct> catalog =
        _ref.read(catalogProductsProvider).asData?.value ?? <CatalogProduct>[];
    for (final CatalogProduct item in catalog) {
      if (Platform.isAndroid && item.googleProductId == purchase.productID) {
        return item.id;
      }
      if (Platform.isIOS && item.appleProductId == purchase.productID) {
        return item.id;
      }
    }
    return null;
  }

  String? _accountToken() {
    final AccountSession? session =
        _ref.read(accountControllerProvider).asData?.value;
    final String id = session?.id.trim() ?? '';
    if (id.isEmpty) {
      return null;
    }
    return id;
  }
}

class StorePurchaseException implements Exception {
  const StorePurchaseException(this.code);

  final String code;

  @override
  String toString() => 'StorePurchaseException($code)';
}

bool isAlreadyOwnedStoreSignal({String? code, String? message}) {
  final String blob = '${code ?? ''} ${message ?? ''}'.toLowerCase();
  return blob.contains('already own') ||
      blob.contains('item_already_owned') ||
      blob.contains('itemalreadyowned');
}

bool isAlreadyOwnedStoreError(StorePurchaseException error) {
  return isAlreadyOwnedStoreSignal(code: error.code, message: error.code) ||
      error.code == 'already_owned_sync';
}
