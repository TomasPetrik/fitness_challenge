import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:fitness_challenge/features/premium/presentation/widgets/premium_crown.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Crown in the tab header. Shown when this phone is in the premium mode.
class PremiumHeaderButton extends ConsumerWidget {
  const PremiumHeaderButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(featurePolicyProvider).allows(PremiumFeature.history)) {
      return const SizedBox.shrink();
    }
    final String location = GoRouter.of(context).state.matchedLocation;
    if (location == '/onboarding') {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: context.l10n.paywallTitle,
      onPressed: () => context.push('/paywall'),
      icon: const PremiumCrown(size: 26),
    );
  }
}
