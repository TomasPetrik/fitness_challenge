import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/core/network/auth_rest_client.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:flutter/foundation.dart';

class AccountApi {
  AccountApi({
    required Dio dio,
    required AuthRestClient client,
    required SecureStore store,
    required DeviceInstallation installation,
    required DeviceInfoSource deviceInfo,
  }) : _dio = dio,
       _client = client,
       _store = store,
       _installation = installation,
       _deviceInfo = deviceInfo;

  final Dio _dio;
  final AuthRestClient _client;
  final SecureStore _store;
  final DeviceInstallation _installation;
  final DeviceInfoSource _deviceInfo;

  Future<void> requestCode(String email, String purpose) {
    return _guard(
      _client.requestCode(<String, dynamic>{
        'email': email.trim(),
        'purpose': purpose,
        // Asks for the email button that opens the app with the code.
        if (defaultTargetPlatform == TargetPlatform.android) 'app_link': true,
      }),
    );
  }

  Future<void> verifyCode(String email, String code, String purpose) async {
    final Map<String, String> device = await _device();
    await _store.changeSession(() async {
      final Object? body = await _guard(
        _client.verifyCode(<String, dynamic>{
          'email': email.trim(),
          'code': code,
          'purpose': purpose,
          ...device,
        }),
      );
      await _saveTokens(body);
    });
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

  Future<void> logoutEverywhere() async {
    try {
      await _client.logoutAll();
    } on DioException {
      // Local sign-out still happens below.
    }
    await _store.clearUserSession();
  }

  Future<void> deleteAccount() async {
    await _guard(_dio.delete<Object>('/api/v1/auth/account'));
    await _store.clearUserSession();
  }

  Future<void> verifyGooglePurchase({
    required String catalogProductId,
    required String purchaseToken,
  }) {
    return _guard(
      _dio.post<Object>(
        '/api/v1/purchases/google/verify',
        data: <String, String>{
          'product_id': catalogProductId,
          'purchase_token': purchaseToken,
        },
      ),
    );
  }

  Future<void> verifyApplePurchase({
    required String catalogProductId,
    required String signedTransaction,
  }) {
    return _guard(
      _dio.post<Object>(
        '/api/v1/purchases/apple/verify',
        data: <String, String>{
          'product_id': catalogProductId,
          'signed_transaction': signedTransaction,
        },
      ),
    );
  }

  Future<void> syncApplePurchases(List<String> signedTransactions) {
    return _guard(
      _dio.post<Object>(
        '/api/v1/purchases/apple/sync',
        data: <String, Object>{'signed_transactions': signedTransactions},
      ),
    );
  }

  Future<TrainingPlanDocument> programPlan(String productId) async {
    return (await fetchProgramPlan(productId)).document;
  }

  /// Plan JSON body plus parsed document (for disk cache).
  Future<({TrainingPlanDocument document, Object? body})> fetchProgramPlan(
    String productId,
  ) async {
    try {
      final Response<Object?> response = await _dio.get<Object?>(
        '/api/v1/me/programs/$productId/plan',
      );
      final TrainingPlanDocument? document = TrainingPlanDocument.fromJson(
        response.data,
      );
      if (document == null) {
        throw const AuthFailure('unavailable');
      }
      return (document: document, body: response.data);
    } on DioException catch (error) {
      throw AuthFailure.fromException(error) ?? const AuthFailure('internal');
    }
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
