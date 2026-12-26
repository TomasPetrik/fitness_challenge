import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/core/network/auth_rest_client.dart';
import 'package:fitness_challenge/core/network/fitness_rest_client.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/core/storage/user_session_file_store.dart';
import 'package:fitness_challenge/features/account/data/account_api.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

const String _verify = '/api/v1/auth/verify-code';
const String _release = '/api/v1/devices/release-account';

/// The email button brings the app back and hands over the code at once. The
/// app then reads the config and checks the code at the same moment.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory sandbox;
  late SecureStore store;
  late _Server server;
  late AccountApi account;
  late FitnessApi fitness;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    sandbox = await Directory.systemTemp.createTemp('sign_in_release');
    store = SecureStore(session: UserSessionFileStore(() async => sandbox));
    server = _Server();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = server;
    final _PhoneInfo phone = _PhoneInfo();
    final DeviceInstallation installation = DeviceInstallation(
      deviceInfo: phone,
      secureStore: store,
    );
    account = AccountApi(
      dio: dio,
      client: AuthRestClient(dio),
      store: store,
      installation: installation,
      deviceInfo: phone,
    );
    fitness = FitnessApi(
      client: FitnessRestClient(dio),
      userClient: FitnessRestClient(dio),
      secureStore: store,
      installation: installation,
      deviceInfo: phone,
      packageInfo: () async => PackageInfo(
        appName: 'app',
        packageName: 'app',
        version: '1.0.0',
        buildNumber: '1',
      ),
    );
  });

  tearDown(() => sandbox.delete(recursive: true));

  test('a sign-in that is finishing is not released', () async {
    final Completer<void> gate = server.hold(_verify);
    final Future<void> signIn = account.verifyCode('a@b.c', '123456', 'login');
    await server.reached(_verify);

    final Future<void> release = fitness.releaseAccountIfGuest();
    await _settle();
    gate.complete();
    await Future.wait(<Future<void>>[signIn, release]);

    expect(server.requests, <String>[_verify]);
    expect(await store.readRefreshToken(), 'refresh');
  });

  test('a sign-in waits for a release that is already on its way', () async {
    final Completer<void> gate = server.hold(_release);
    final Future<void> release = fitness.releaseAccountIfGuest();
    await server.reached(_release);

    final Future<void> signIn = account.verifyCode('a@b.c', '123456', 'login');
    await _settle();
    expect(server.requests, <String>[_release]);

    gate.complete();
    await Future.wait(<Future<void>>[signIn, release]);
    expect(server.requests, <String>[_release, _verify]);
    expect(await store.readRefreshToken(), 'refresh');
  });

  test('a rejected code leaves the phone a guest that is released', () async {
    server.rejectCode = true;

    await expectLater(
      account.verifyCode('a@b.c', '000000', 'login'),
      throwsA(isA<AuthFailure>()),
    );
    await fitness.releaseAccountIfGuest();

    expect(server.requests, <String>[_verify, _release]);
  });

  test('a release the server refuses does not block the sign-in', () async {
    server.rejectRelease = true;

    await fitness.releaseAccountIfGuest();
    await account.verifyCode('a@b.c', '123456', 'login');

    expect(await store.readRefreshToken(), 'refresh');
  });
}

/// Real file reads need real time to finish.
Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 100));

final class _PhoneInfo extends DeviceInfoSource {
  @override
  Future<CollectedDeviceInfo> collect() async => const CollectedDeviceInfo(
    platform: 'android',
    deviceIdentifier: 'phone',
    model: 'Phone',
  );
}

final class _Server implements HttpClientAdapter {
  final List<String> requests = <String>[];
  final Map<String, Completer<void>> _gates = <String, Completer<void>>{};
  final Map<String, Completer<void>> _arrivals = <String, Completer<void>>{};
  bool rejectCode = false;
  bool rejectRelease = false;

  Completer<void> hold(String path) => _gates[path] = Completer<void>();

  Future<void> reached(String path) =>
      _arrivals.putIfAbsent(path, Completer<void>.new).future;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = options.path;
    requests.add(path);
    final Completer<void> arrival = _arrivals.putIfAbsent(
      path,
      Completer<void>.new,
    );
    if (!arrival.isCompleted) {
      arrival.complete();
    }
    await _gates[path]?.future;
    final bool rejected = path == _verify ? rejectCode : rejectRelease;
    return ResponseBody.fromString(
      jsonEncode(
        rejected
            ? <String, Object>{'error': 'invalid_code'}
            : <String, String>{
                'access_token': 'access',
                'refresh_token': 'refresh',
              },
      ),
      rejected ? 401 : 200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
