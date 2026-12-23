import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const PurchasedProgram beginner = PurchasedProgram(
    id: kBeginnerProgramId,
    name: 'ZAČIATOČNÍK',
  );
  const PurchasedProgram advanced = PurchasedProgram(
    id: kAdvancedProgramId,
    name: 'POKROČILÝ',
  );
  const PurchasedProgram professional = PurchasedProgram(
    id: kProfessionalProgramId,
    name: 'PROFESSIONAL',
  );

  test('no session yields no tab program', () {
    expect(ownedProgramsForTab(null), isEmpty);
    expect(ownedProgramIdForTab(null), isNull);
  });

  test('empty programs yields no tab program', () {
    expect(
      ownedProgramsForTab(
        const AccountSession(
          email: 'a@b.c',
          premium: true,
          programs: <PurchasedProgram>[],
        ),
      ),
      isEmpty,
    );
  });

  test('orders owned plans from beginner to professional', () {
    const AccountSession session = AccountSession(
      email: 'a@b.c',
      premium: true,
      programs: <PurchasedProgram>[advanced, professional, beginner],
    );
    expect(
      ownedProgramsForTab(session).map((PurchasedProgram p) => p.id).toList(),
      <String>[kBeginnerProgramId, kAdvancedProgramId, kProfessionalProgramId],
    );
  });

  test('opens the active owned plan when one is selected', () {
    expect(
      selectedOwnedProgramId(
        owned: const <PurchasedProgram>[beginner, advanced, professional],
        activeId: kAdvancedProgramId,
      ),
      kAdvancedProgramId,
    );
  });

  test('hides the plan picker when only one plan is owned', () {
    expect(
      showOwnedProgramMenu(const <PurchasedProgram>[professional]),
      isFalse,
    );
    expect(showOwnedProgramMenu(const <PurchasedProgram>[]), isFalse);
  });

  test('shows the plan picker when more than one plan is owned', () {
    expect(
      showOwnedProgramMenu(const <PurchasedProgram>[beginner, professional]),
      isTrue,
    );
  });

  test('counts duplicate entitlements as one owned plan', () {
    const AccountSession session = AccountSession(
      email: 'a@b.c',
      premium: true,
      programs: <PurchasedProgram>[professional, professional],
    );
    expect(ownedProgramsForTab(session), hasLength(1));
    expect(showOwnedProgramMenu(ownedProgramsForTab(session)), isFalse);
  });

  test('opens the highest owned plan when none is active', () {
    expect(
      selectedOwnedProgramId(
        owned: const <PurchasedProgram>[beginner, advanced, professional],
        activeId: null,
      ),
      kProfessionalProgramId,
    );
  });
}
