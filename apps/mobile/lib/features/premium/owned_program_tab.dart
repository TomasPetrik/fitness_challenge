import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/active_program_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Catalog order for the three training plans sold in the app.
const String kBeginnerProgramId = '01a23b76-bb8e-7160-896f-170f6c3958df';
const String kAdvancedProgramId = '01a2390c-d897-7ccb-9f3b-081c23f74ac7';
const String kProfessionalProgramId = '01a2f3c0-7c11-7a11-9c01-000000000049';

int ownedProgramTabRank(String productId) {
  return switch (productId) {
    kBeginnerProgramId => 0,
    kAdvancedProgramId => 1,
    kProfessionalProgramId => 2,
    _ => 100,
  };
}

/// Owned plans for the shell program tab, in beginner → professional order.
List<PurchasedProgram> ownedProgramsForTab(AccountSession? session) {
  if (session == null || session.programs.isEmpty) {
    return const <PurchasedProgram>[];
  }
  final Map<String, PurchasedProgram> unique = <String, PurchasedProgram>{};
  for (final PurchasedProgram program in session.programs) {
    unique.putIfAbsent(program.id, () => program);
  }
  final List<PurchasedProgram> programs = unique.values.toList();
  programs.sort((PurchasedProgram a, PurchasedProgram b) {
    final int rank = ownedProgramTabRank(
      a.id,
    ).compareTo(ownedProgramTabRank(b.id));
    if (rank != 0) {
      return rank;
    }
    return a.name.compareTo(b.name);
  });
  return programs;
}

/// Plan shown on the program tab. The active plan wins when the account owns it.
String? selectedOwnedProgramId({
  required List<PurchasedProgram> owned,
  required String? activeId,
}) {
  if (owned.isEmpty) {
    return null;
  }
  if (activeId != null) {
    for (final PurchasedProgram program in owned) {
      if (program.id == activeId) {
        return activeId;
      }
    }
  }
  return owned.last.id;
}

/// The plan picker is useful only when the account owns more than one plan.
bool showOwnedProgramMenu(List<PurchasedProgram> programs) {
  return programs.length > 1;
}

/// Kept for call sites that only need to know whether a plan is owned.
String? ownedProgramIdForTab(AccountSession? session) {
  return selectedOwnedProgramId(
    owned: ownedProgramsForTab(session),
    activeId: null,
  );
}

final ownedProgramsForTabProvider = Provider<List<PurchasedProgram>>((Ref ref) {
  final AccountSession? session = ref
      .watch(accountControllerProvider)
      .asData
      ?.value;
  return ownedProgramsForTab(session);
});

/// The personalized plan and the plan on Home belong to the PROFESIONÁL program.
final ownsPersonalizedPlanProvider = Provider<bool>((Ref ref) {
  return ref
      .watch(ownedProgramsForTabProvider)
      .any((PurchasedProgram program) => program.id == kProfessionalProgramId);
});

final ownedProgramTabIdProvider = Provider<String?>((Ref ref) {
  final List<PurchasedProgram> owned = ref.watch(ownedProgramsForTabProvider);
  final String? activeId = ref.watch(activeProgramIdProvider).asData?.value;
  return selectedOwnedProgramId(owned: owned, activeId: activeId);
});
