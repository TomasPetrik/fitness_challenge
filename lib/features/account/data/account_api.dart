import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/core/network/auth_rest_client.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';

class AccountApi {
  AccountApi({
    required AuthRestClient client,
    required SecureStore store,
    required DeviceInstallation installation,
    required DeviceInfoSource deviceInfo,
  }) : _client = client,
       _store = store,
       _installation = installation,
       _deviceInfo = deviceInfo;

  final AuthRestClient _client;
  final SecureStore _store;
  final DeviceInstallation _installation;
  final DeviceInfoSource _deviceInfo;

  Future<void> register(String email, String password) {
    return _guard(
      _client.register(<String, dynamic>{
        'email': email.trim(),
        'password': password,
      }),
    );
  }

  Future<void> login(String email, String password) async {
    final Object? body = await _guard(
      _client.login(<String, dynamic>{
        'email': email.trim(),
        'password': password,
        ...await _device(),
      }),
    );
    await _saveTokens(body);
  }

  Future<void> forgotPassword(String email) {
    return _guard(
      _client.forgotPassword(<String, dynamic>{'email': email.trim()}),
    );
  }

  Future<void> requestCode(String email, String purpose) {
    return _guard(
      _client.requestCode(<String, dynamic>{
        'email': email.trim(),
        'purpose': purpose,
      }),
    );
  }

  Future<void> verifyCode(String email, String code, String purpose) async {
    final Object? body = await _guard(
      _client.verifyCode(<String, dynamic>{
        'email': email.trim(),
        'code': code,
        'purpose': purpose,
        ...await _device(),
      }),
    );
    await _saveTokens(body);
  }

  Future<AccountSession?> current() async {
    final Object? user = await _guard(_client.me());
    final Object? entitlements = await _guard(_client.entitlements());
    return AccountSession.fromParts(user, entitlements);
  }

  Future<void> logout() async {
    try {
      await _client.logout();
    } on DioException {
      // The phone still forgets the account if the server is unreachable.
    }
    await _store.clearUserSession();
  }

  Future<Map<String, String>> _device() async {
    final String installationId = await _installation.resolve();
    final CollectedDeviceInfo device = await _deviceInfo.collect();
    return <String, String>{
      'device_id': installationId,
      'device_name': device.model ?? '',
      'platform': Platform.isIOS ? 'ios' : 'android',
    };
  }

  Future<void> _saveTokens(Object? body) async {
    if (body is! Map) {
      throw const AuthFailure('invalid_request');
    }
    final Object? access = body['access_token'];
    final Object? refresh = body['refresh_token'];
    if (access is! String || refresh is! String) {
      throw const AuthFailure('invalid_request');
    }
    await _store.writeAccessToken(access);
    await _store.writeRefreshToken(refresh);
  }

  Future<Object?> _guard(Future<dynamic> request) async {
    try {
      return await request;
    } on DioException catch (error) {
      throw AuthFailure.fromException(error) ?? const AuthFailure('internal');
    }
  }
}
