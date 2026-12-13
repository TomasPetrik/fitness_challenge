import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a guest keeps history closed; server marks premium when a plan includes it', () {
    const FeaturePolicy guest = FeaturePolicy.free;
    final FeaturePolicy withPlan = FeaturePolicy.fromSession(
      const AccountSession(
        email: 'jan@gmail.com',
        premium: true,
        programs: <PurchasedProgram>[
          PurchasedProgram(id: 'plan', name: 'FITNESS CHALLENGE'),
        ],
      ),
    );
    expect(guest.allows(PremiumFeature.history), isFalse);
    expect(withPlan.allows(PremiumFeature.history), isTrue);
  });

  test('premium opens history, analytics, and progress', () {
    final FeaturePolicy policy = FeaturePolicy.fromSession(
      const AccountSession(
        email: 'jan@gmail.com',
        premium: true,
        programs: <PurchasedProgram>[],
      ),
    );
    expect(policy.allows(PremiumFeature.history), isTrue);
    expect(policy.allows(PremiumFeature.analytics), isTrue);
    expect(policy.allows(PremiumFeature.progress), isTrue);
  });

  test(
    'global premium opens the app and global free leaves the entitlement',
    () {
      final AccountSession paid = const AccountSession(
        email: 'jan@gmail.com',
        premium: true,
        programs: <PurchasedProgram>[],
      );
      expect(
        FeaturePolicy.resolve(
          session: null,
          force: AccessForce.premium,
        ).allows(PremiumFeature.history),
        isTrue,
      );
      expect(
        FeaturePolicy.resolve(
          session: paid,
          force: AccessForce.none,
        ).allows(PremiumFeature.history),
        isTrue,
      );
      expect(
        FeaturePolicy.resolve(
          session: paid,
          force: AccessForce.free,
        ).allows(PremiumFeature.history),
        isFalse,
      );
    },
  );
}
