import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Paywall purchase waiting for sign-in (catalog product id + route to reopen).
class PendingStorePurchase {
  const PendingStorePurchase({
    required this.catalogProductId,
    required this.returnPath,
  });

  final String catalogProductId;
  /// Path and query without resume flag, e.g. `/paywall` or `/settings/paywall`.
  final String returnPath;
}

class PendingStorePurchaseController extends Notifier<PendingStorePurchase?> {
  @override
  PendingStorePurchase? build() => null;

  void stash({
    required String catalogProductId,
    required String returnPath,
  }) {
    state = PendingStorePurchase(
      catalogProductId: catalogProductId,
      returnPath: returnPath,
    );
  }

  void clear() => state = null;
}

final pendingStorePurchaseProvider =
    NotifierProvider<PendingStorePurchaseController, PendingStorePurchase?>(
      PendingStorePurchaseController.new,
    );

/// True while user is in paywall checkout (until success or leaving paywall).
class PaywallCheckoutActive extends Notifier<bool> {
  @override
  bool build() => false;

  void activate() => state = true;

  void deactivate() => state = false;
}

final paywallCheckoutActiveProvider =
    NotifierProvider<PaywallCheckoutActive, bool>(PaywallCheckoutActive.new);

/// Prevents paywall remounts from auto-opening Play in a loop (`resumePurchase` URL).
class PaywallAutoResumeGate extends Notifier<String?> {
  @override
  String? build() => null;

  bool claim(String catalogProductId) {
    if (state == catalogProductId) {
      return false;
    }
    state = catalogProductId;
    return true;
  }

  void reset() => state = null;
}

final paywallAutoResumeGateProvider =
    NotifierProvider<PaywallAutoResumeGate, String?>(PaywallAutoResumeGate.new);

String paywallResumeUri(PendingStorePurchase pending) {
  final Uri base = Uri.parse(pending.returnPath);
  final Map<String, String> params = Map<String, String>.from(base.queryParameters)
    ..['resumePurchase'] = pending.catalogProductId;
  return Uri(path: base.path, queryParameters: params).toString();
}