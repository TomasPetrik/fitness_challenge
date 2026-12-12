import 'package:fitness_challenge/features/premium/pending_store_purchase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// After auth, reopen paywall and resume in-app purchase if user started checkout.
bool goToPaywallIfPurchasePending(BuildContext context, WidgetRef ref) {
  final PendingStorePurchase? pending = ref.read(pendingStorePurchaseProvider);
  if (pending == null) {
    return false;
  }
  ref.read(paywallCheckoutActiveProvider.notifier).activate();
  context.go(paywallResumeUri(pending));
  return true;
}