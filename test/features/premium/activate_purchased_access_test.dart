import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/activate_purchased_access.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accountHasPurchasedAccess is true with premium or programs', () {
    expect(accountHasPurchasedAccess(null), isFalse);
    expect(
      accountHasPurchasedAccess(
        const AccountSession(
          email: 'a@b.c',
          premium: true,
          programs: <PurchasedProgram>[],
        ),
      ),
      isTrue,
    );
    expect(
      accountHasPurchasedAccess(
        const AccountSession(
          email: 'a@b.c',
          premium: false,
          programs: <PurchasedProgram>[
            PurchasedProgram(id: 'plan-1', name: 'Beginner'),
          ],
        ),
      ),
      isTrue,
    );
    expect(
      accountHasPurchasedAccess(
        const AccountSession(
          email: 'a@b.c',
          premium: false,
          programs: <PurchasedProgram>[],
        ),
      ),
      isFalse,
    );
  });
}