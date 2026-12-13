import 'dart:async';

import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/core/network/single_flight.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one refresh is shared while it is still running', () async {
    final Completer<void> gate = Completer<void>();
    var calls = 0;
    final SingleFlight flight = SingleFlight();
    final Future<bool> first = flight.share(() async {
      calls += 1;
      await gate.future;
      return true;
    });
    final Future<bool> second = flight.share(() async {
      calls += 1;
      await gate.future;
      return true;
    });
    gate.complete();
    expect(await Future.wait(<Future<bool>>[first, second]), <bool>[
      true,
      true,
    ]);
    expect(calls, 1);
  });

  test('auth errors keep the server code', () {
    expect(
      AuthFailure.fromBody(<String, Object>{
        'error': <String, String>{'code': 'expired_code', 'message': 'gone'},
      })?.code,
      'expired_code',
    );
    expect(AuthFailure.fromBody(<String, Object>{}), isNull);
  });

  test('session json round-trips through disk fields', () {
    const AccountSession session = AccountSession(
      email: 'jan@gmail.com',
      premium: true,
      programs: <PurchasedProgram>[
        PurchasedProgram(id: 'plan', name: 'GOLD'),
      ],
    );
    final AccountSession? decoded = AccountSession.fromJson(session.toJson());
    expect(decoded?.email, session.email);
    expect(decoded?.premium, isTrue);
    expect(decoded?.programs.single.id, 'plan');
  });

  test('entitlements keep premium off when the purchase is only a program', () {
    final AccountSession? session = AccountSession.fromParts(
      <String, Object>{'email': 'jan@gmail.com'},
      <String, Object>{
        'premium': false,
        'purchased_programs': <Object>[
          <String, String>{
            'product_id': 'plan',
            'name': 'FITNESS CHALLENGE',
            'status': 'active',
          },
        ],
      },
    );
    expect(session?.email, 'jan@gmail.com');
    expect(session?.premium, isFalse);
    expect(session?.programs.single.name, 'FITNESS CHALLENGE');
  });

  test('session list keeps only this account and marks the current phone', () {
    final List<AccountDeviceSession> sessions = AccountDeviceSession.listFrom(
      <String, Object>{
        'sessions': <Object>[
          <String, Object>{
            'id': 'phone-a',
            'device_name': 'iPhone',
            'platform': 'ios',
            'current': true,
          },
          <String, Object>{
            'id': 'phone-b',
            'device_name': 'Pixel',
            'platform': 'android',
            'current': false,
          },
        ],
      },
    );
    expect(sessions, hasLength(2));
    expect(sessions.first.current, isTrue);
    expect(sessions.last.label, 'Pixel · android');
  });
}
