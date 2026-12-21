import 'dart:async';

import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/features/premium/presentation/widgets/premium_crown.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Current route when the widget tree includes [GoRouter]; empty in unit tests.
String premiumHeaderMatchedLocation(BuildContext context) {
  return GoRouter.maybeOf(context)?.state.matchedLocation ?? '';
}

/// True when the paywall crown should appear in a tab header.
bool showPremiumPaywallCrown(WidgetRef ref, String matchedLocation) {
  if (ref.watch(featurePolicyProvider).premium) {
    return false;
  }
  if (matchedLocation == '/onboarding') {
    return false;
  }
  return true;
}

Widget paywallCrownHeaderButton(BuildContext context, WidgetRef ref) {
  return IconButton(
    tooltip: context.l10n.paywallTitle,
    onPressed: () {
      unawaited(
        ref.read(catalogProductsProvider.notifier).refreshForStorefront(),
      );
      context.push('/paywall');
    },
    icon: const PremiumCrown(size: 26),
  );
}

/// Crown in the tab header. Shown on free phones (including a forced free preview).
class PremiumHeaderButton extends ConsumerWidget {
  const PremiumHeaderButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!showPremiumPaywallCrown(
      ref,
      premiumHeaderMatchedLocation(context),
    )) {
      return const SizedBox.shrink();
    }
    return paywallCrownHeaderButton(context, ref);
  }
}