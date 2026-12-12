import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/data/store_purchase_service.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Paywall „activate access“ waiting for sign-in.
class PendingActivateAccess {
  const PendingActivateAccess({required this.returnPath});

  final String returnPath;
}

class PendingActivateAccessController extends Notifier<PendingActivateAccess?> {
  @override
  PendingActivateAccess? build() => null;

  void stash({required String returnPath}) {
    state = PendingActivateAccess(returnPath: returnPath);
  }

  void clear() => state = null;
}

final pendingActivateAccessProvider =
    NotifierProvider<PendingActivateAccessController, PendingActivateAccess?>(
      PendingActivateAccessController.new,
    );

enum ActivateAccessOutcome {
  unlocked,
  nothingFound,
  storeUnavailable,
  storeError,
  purchaseLinkedElsewhere,
}

class ActivateAccessResult {
  const ActivateAccessResult(this.outcome);

  final ActivateAccessOutcome outcome;
}

bool accountHasPurchasedAccess(AccountSession? session) {
  if (session == null) {
    return false;
  }
  return session.premium || session.programs.isNotEmpty;
}

/// Refresh server entitlements, then verify Play purchases for the signed-in user.
Future<ActivateAccessResult> activatePurchasedAccess(WidgetRef ref) async {
  final AccountController account = ref.read(accountControllerProvider.notifier);
  await account.refresh();
  final AccountSession? before = ref.read(accountControllerProvider).asData?.value;
  if (accountHasPurchasedAccess(before)) {
    return const ActivateAccessResult(ActivateAccessOutcome.unlocked);
  }

  final StorePurchaseService billing = ref.read(storePurchaseServiceProvider);
  if (!billing.supportsStorePurchase) {
    return const ActivateAccessResult(ActivateAccessOutcome.storeUnavailable);
  }

  try {
    prefetchCatalogProducts(ref.read(catalogProductsProvider.future));
    await ref.read(catalogProductsProvider.future);
    await billing.restore();
  } on AuthFailure catch (error) {
    if (error.code == 'purchase_linked_elsewhere') {
      return const ActivateAccessResult(
        ActivateAccessOutcome.purchaseLinkedElsewhere,
      );
    }
    rethrow;
  } on StorePurchaseException {
    await account.refresh();
    final AccountSession? after = ref.read(accountControllerProvider).asData?.value;
    if (accountHasPurchasedAccess(after)) {
      return const ActivateAccessResult(ActivateAccessOutcome.unlocked);
    }
    return const ActivateAccessResult(ActivateAccessOutcome.storeError);
  }

  await account.refresh();
  final AccountSession? after = ref.read(accountControllerProvider).asData?.value;
  if (accountHasPurchasedAccess(after)) {
    return const ActivateAccessResult(ActivateAccessOutcome.unlocked);
  }
  return const ActivateAccessResult(ActivateAccessOutcome.nothingFound);
}