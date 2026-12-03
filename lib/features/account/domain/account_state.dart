class PurchasedProgram {
  const PurchasedProgram({required this.id, required this.name});

  final String id;
  final String name;
}

class AccountSession {
  const AccountSession({
    required this.email,
    required this.premium,
    required this.programs,
  });

  final String email;
  final bool premium;
  final List<PurchasedProgram> programs;

  static AccountSession? fromParts(Object? user, Object? entitlements) {
    if (user is! Map) {
      return null;
    }
    final Object? email = user['email'];
    if (email is! String || email.isEmpty) {
      return null;
    }
    var premium = false;
    final programs = <PurchasedProgram>[];
    if (entitlements is Map) {
      premium = entitlements['premium'] == true;
      final Object? raw = entitlements['purchased_programs'];
      if (raw is List) {
        for (final Object? item in raw) {
          if (item is! Map) {
            continue;
          }
          final Object? id = item['product_id'];
          final Object? name = item['name'];
          if (id is String && name is String && name.isNotEmpty) {
            programs.add(PurchasedProgram(id: id, name: name));
          }
        }
      }
    }
    return AccountSession(email: email, premium: premium, programs: programs);
  }
}
