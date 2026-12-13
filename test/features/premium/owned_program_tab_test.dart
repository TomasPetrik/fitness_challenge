import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const AccountSession session = AccountSession(
    email: 'a@b.c',
    premium: true,
    programs: <PurchasedProgram>[
      PurchasedProgram(id: 'gold', name: 'Gold'),
    ],
  );

  test('no session yields no tab program', () {
    expect(ownedProgramIdForTab(null), isNull);
  });

  test('empty programs yields no tab program', () {
    expect(
      ownedProgramIdForTab(
        const AccountSession(email: 'a@b.c', premium: true, programs: <PurchasedProgram>[]),
      ),
      isNull,
    );
  });

  test('uses the single owned plan', () {
    expect(ownedProgramIdForTab(session), 'gold');
  });
}