class AccountDeviceSession {
  const AccountDeviceSession({
    required this.id,
    required this.label,
    required this.current,
  });

  final String id;
  final String label;
  final bool current;

  static List<AccountDeviceSession> listFrom(Object? body) {
    if (body is! Map) {
      return const <AccountDeviceSession>[];
    }
    final Object? raw = body['sessions'];
    if (raw is! List) {
      return const <AccountDeviceSession>[];
    }
    final sessions = <AccountDeviceSession>[];
    for (final Object? item in raw) {
      if (item is! Map) {
        continue;
      }
      final Map<String, Object?> row = Map<String, Object?>.from(item);
      final Object? id = row['id'];
      if (id is! String || id.isEmpty) {
        continue;
      }
      final Object? name = row['device_name'];
      final Object? platform = row['platform'];
      final String label = <String>[
        if (name is String && name.isNotEmpty) name,
        if (platform is String && platform.isNotEmpty) platform,
      ].join(' · ');
      sessions.add(
        AccountDeviceSession(
          id: id,
          label: label,
          current: row['current'] == true,
        ),
      );
    }
    return sessions;
  }
}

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
    this.id = '',
  });

  final String id;
  final String email;
  final bool premium;
  final List<PurchasedProgram> programs;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      if (id.isNotEmpty) 'id': id,
      'email': email,
      'premium': premium,
      'purchased_programs': <Map<String, String>>[
        for (final PurchasedProgram program in programs)
          <String, String>{
            'product_id': program.id,
            'name': program.name,
          },
      ],
    };
  }

  static AccountSession? fromJson(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final Map<String, Object?> map = Map<String, Object?>.from(raw);
    return fromParts(
      <String, Object?>{'email': map['email'], 'id': map['id']},
      <String, Object?>{
        'premium': map['premium'],
        'purchased_programs': map['purchased_programs'],
      },
    );
  }

  static AccountSession? fromParts(Object? user, Object? entitlements) {
    if (user is! Map) {
      return null;
    }
    final Object? email = user['email'];
    if (email is! String || email.isEmpty) {
      return null;
    }
    final Object? rawId = user['id'];
    final String id = rawId is String ? rawId : '';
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
    return AccountSession(
      id: id,
      email: email,
      premium: premium,
      programs: programs,
    );
  }
}
