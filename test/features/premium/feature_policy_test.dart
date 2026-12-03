import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a guest and a program-only account keep history closed', () {
    const FeaturePolicy guest = FeaturePolicy.free;
    final FeaturePolicy programOnly = FeaturePolicy.fromSession(
      const AccountSession(
        email: 'jan@gmail.com',
        premium: false,
        programs: <PurchasedProgram>[
          PurchasedProgram(id: 'plan', name: 'FITNESS CHALLENGE'),
        ],
      ),
    );
    for (final FeaturePolicy policy in <FeaturePolicy>[guest, programOnly]) {
      expect(policy.allows(PremiumFeature.history), isFalse);
      expect(policy.allows(PremiumFeature.analytics), isFalse);
      expect(policy.allows(PremiumFeature.progress), isFalse);
    }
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
