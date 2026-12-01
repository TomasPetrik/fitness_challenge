import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/backend/data/training_payload.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

class FitnessApi {
  FitnessApi({
    required this.baseUrl,
    required http.Client client,
    required SecureStore secureStore,
    required DeviceInstallation installation,
    required DeviceInfoSource deviceInfo,
    required Future<PackageInfo> Function() packageInfo,
    required void Function(UpdatePolicy policy) onUpdateRequired,
  }) : _client = client,
       _secureStore = secureStore,
       _installation = installation,
       _deviceInfo = deviceInfo,
       _packageInfo = packageInfo,
       _onUpdateRequired = onUpdateRequired;

  final String baseUrl;
  final http.Client _client;
  final SecureStore _secureStore;
  final DeviceInstallation _installation;
  final DeviceInfoSource _deviceInfo;
  final Future<PackageInfo> Function() _packageInfo;
  final void Function(UpdatePolicy policy) _onUpdateRequired;

  Future<void> register() async {
    final info = await _packageInfo();
    final device = await _deviceInfo.collect();
    final installationId = await _installation.resolve();
    final token = await _secureStore.readDeviceToken();
    final response = await _send(
      method: 'POST',
      path: '/api/v1/devices/register',
      token: token,
      info: info,
      body: <String, Object?>{
        'installation_id': installationId,
        'device_identifier': device.deviceIdentifier,
        'platform': device.platform,
        'device': <String, Object>{
          'manufacturer': device.manufacturer ?? '',
          'model': device.model ?? '',
          'os_version': device.osVersion ?? '',
        },
        'app': <String, String>{
          'version': info.version,
          'build': info.buildNumber,
        },
      },
    );
    final issued = response['device_token'];
    if (issued is String && issued.isNotEmpty) {
      await _secureStore.writeDeviceToken(issued);
    }
  }

  Future<UpdatePolicy> fetchUpdate() async {
    final info = await _packageInfo();
    final platform = Platform.isIOS ? 'ios' : 'android';
    final build = int.tryParse(info.buildNumber) ?? 0;
    final response = await _send(
      method: 'GET',
      path: '/api/v1/app/config?platform=$platform&build=$build',
      token: null,
      info: info,
    );
    final update = response['update'];
    if (update is! Map) {
      return UpdatePolicy(
        status: UpdateStatus.none,
        minSupportedBuild: 0,
        latestBuild: build,
      );
    }
    return UpdatePolicy.fromJson(Map<String, Object?>.from(update));
  }

  Future<List<SavedTraining>> download() async {
    final info = await _packageInfo();
    var token = await _secureStore.readDeviceToken();
    if (token == null || token.isEmpty) {
      await register();
      token = await _secureStore.readDeviceToken();
    }
    return readAllTrainingPages((String? cursor) {
      return _send(
        method: 'GET',
        path: trainingPagePath(cursor),
        token: token,
        info: info,
      );
    });
  }

  Future<void> upload(List<SavedTraining> trainings) async {
    if (trainings.isEmpty) {
      return;
    }
    final info = await _packageInfo();
    var token = await _secureStore.readDeviceToken();
    if (token == null || token.isEmpty) {
      await register();
      token = await _secureStore.readDeviceToken();
    }
    for (var start = 0; start < trainings.length; start += 20) {
      final end = start + 20 > trainings.length ? trainings.length : start + 20;
      await _send(
        method: 'POST',
        path: '/api/v1/trainings',
        token: token,
        info: info,
        body: <String, Object>{
          'trainings': <Map<String, Object>>[
            for (final training in trainings.sublist(start, end))
              trainingPayload(training),
          ],
        },
      );
    }
  }

  Future<Map<String, Object?>> _send({
    required String method,
    required String path,
    required String? token,
    required PackageInfo info,
    Map<String, Object?>? body,
  }) async {
    final platform = Platform.isIOS ? 'ios' : 'android';
    final headers = <String, String>{
      'Accept': 'application/json',
      'X-App-Platform': platform,
      'X-App-Build': info.buildNumber,
      'X-App-Version': info.version,
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('$baseUrl$path');
    final Future<http.Response> request = switch (method) {
      'POST' => _client.post(uri, headers: headers, body: jsonEncode(body)),
      _ => _client.get(uri, headers: headers),
    };
    final response = await request.timeout(const Duration(seconds: 20));
    final decoded = _decode(response.body);
    if (response.statusCode == 426) {
      final update = decoded['update'];
      if (update is Map) {
        _onUpdateRequired(
          UpdatePolicy.fromJson(Map<String, Object?>.from(update)),
        );
      }
      throw const ApiRejected();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ApiRejected();
    }
    return decoded;
  }

  Map<String, Object?> _decode(String body) {
    if (body.isEmpty) {
      return <String, Object?>{};
    }
    final decoded = jsonDecode(body);
    if (decoded is! Map) {
      return <String, Object?>{};
    }
    return Map<String, Object?>.from(decoded);
  }
}

class ApiRejected implements Exception {
  const ApiRejected();
}

/// Page size for [readAllTrainingPages]. The server caps a page at 50.
const int trainingPageSize = 20;

/// Newest page first. [cursor] is the `next_cursor` from the previous page.
String trainingPagePath(String? cursor) {
  return Uri(
    path: '/api/v1/trainings',
    queryParameters: <String, String>{
      'limit': '$trainingPageSize',
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    },
  ).toString();
}

/// Follows `next_cursor` until the server has no further page.
///
/// A later page that fails still keeps the pages already read, so a long
/// history is not thrown away because the last call timed out.
Future<List<SavedTraining>> readAllTrainingPages(
  Future<Map<String, Object?>> Function(String? cursor) fetch,
) async {
  final collected = <SavedTraining>[];
  final seen = <String>{};
  String? cursor;
  for (var page = 0; page < 1000; page++) {
    final Map<String, Object?> response;
    try {
      response = await fetch(cursor);
    } on Object {
      if (collected.isEmpty) {
        rethrow;
      }
      return collected;
    }
    collected.addAll(trainingsFromResponse(response));
    final next = response['next_cursor'];
    if (next is! String || next.isEmpty || !seen.add(next)) {
      return collected;
    }
    cursor = next;
  }
  return collected;
}

List<SavedTraining> trainingsFromResponse(Map<String, Object?> response) {
  final raw = response['trainings'];
  if (raw is! List) {
    return const <SavedTraining>[];
  }
  return <SavedTraining>[
    for (final item in raw)
      if (item is Map)
        if (trainingFromApi(Map<String, Object?>.from(item))
            case final SavedTraining training)
          training,
  ];
}
