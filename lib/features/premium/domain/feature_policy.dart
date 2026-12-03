import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';

/// What a phone may open. The named set stays closed until a later decision
/// adds a feature to the free policy.
enum PremiumFeature { history, analytics, progress }

class FeaturePolicy {
  const FeaturePolicy({required this.premium});

  static const Set<PremiumFeature> closedUntilNamed = <PremiumFeature>{
    PremiumFeature.history,
    PremiumFeature.analytics,
    PremiumFeature.progress,
  };

  final bool premium;

  bool allows(PremiumFeature feature) {
    if (premium) {
      return true;
    }
    return !closedUntilNamed.contains(feature);
  }

  static const FeaturePolicy free = FeaturePolicy(premium: false);

  static FeaturePolicy fromSession(AccountSession? session) {
    return FeaturePolicy(premium: session?.premium ?? false);
  }

  /// A console force replaces the account. No force leaves the entitlement.
  static FeaturePolicy resolve({
    required AccountSession? session,
    required AccessForce force,
  }) {
    return switch (force) {
      AccessForce.premium => const FeaturePolicy(premium: true),
      AccessForce.free => const FeaturePolicy(premium: false),
      AccessForce.none => fromSession(session),
    };
  }
}
