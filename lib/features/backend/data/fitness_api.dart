import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/access/domain/access_mode.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:fitness_challenge/features/backend/data/device_state_payload.dart';
import 'package:fitness_challenge/features/backend/data/training_payload.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

class RemoteAppConfig {
  const RemoteAppConfig({required this.update, required this.access});

  final UpdatePolicy update;
  final AccessMode access;
}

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
  Future<void>? _registering;
  var _deviceKnown = false;

  /// True after registration when this device id already existed on the server.
  ///
  /// The first launch creates the row and this stays false. A later launch,
  /// including a reinstall of the same phone, is the moment settings can load.
  Future<bool> deviceAlreadyKnown() async {
    await register();
    return _deviceKnown;
  }

  Future<void> register() {
    final Future<void>? pending = _registering;
    if (pending != null) {
      return pending;
    }
    final Future<void> run = _register();
    _registering = run;
    return run.whenComplete(() {
      if (identical(_registering, run)) {
        _registering = null;
      }
    });
  }

  Future<void> _register() async {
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
        'environment': AppConfig.current.environment.name,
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
    _deviceKnown = response['created'] == false;
  }

  Future<RemoteAppConfig> fetchRemoteConfig() async {
    final info = await _packageInfo();
    final platform = Platform.isIOS ? 'ios' : 'android';
    final build = int.tryParse(info.buildNumber) ?? 0;
    final response = await _send(
      method: 'GET',
      path: '/api/v1/app/config?platform=$platform&build=$build',
      token: await _bearer(),
      info: info,
    );
    final update = response['update'];
    final policy = update is Map
        ? UpdatePolicy.fromJson(Map<String, Object?>.from(update))
        : UpdatePolicy(
            status: UpdateStatus.none,
            minSupportedBuild: 0,
            latestBuild: build,
          );
    final access = response['access'];
    final mode = access is Map
        ? accessModeFromJson(access['mode'])
        : AccessMode.free;
    return RemoteAppConfig(update: policy, access: mode);
  }

  Future<List<SavedTraining>> download() async {
    final info = await _packageInfo();
    final token = await _bearer();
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
    final token = await _bearer();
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

  Future<AthleteProfile?> downloadProfile() async {
    await register();
    final info = await _packageInfo();
    final response = await _send(
      method: 'GET',
      path: '/api/v1/profile',
      token: await _bearer(),
      info: info,
    );
    return profileFromApi(response['profile']);
  }

  Future<void> uploadProfile(AthleteProfile profile) async {
    final info = await _packageInfo();
    await _send(
      method: 'PUT',
      path: '/api/v1/profile',
      token: await _bearer(),
      info: info,
      body: <String, Object?>{'profile': profileToApi(profile)},
    );
  }

  Future<AppSettings?> downloadSettings() async {
    final info = await _packageInfo();
    final response = await _send(
      method: 'GET',
      path: '/api/v1/settings',
      token: await _bearer(),
      info: info,
    );
    return AppSettings.fromApi(response['settings']);
  }

  Future<void> uploadSettings(AppSettings settings) async {
    if (settings.isEmpty) {
      return;
    }
    final info = await _packageInfo();
    await _send(
      method: 'PUT',
      path: '/api/v1/settings',
      token: await _bearer(),
      info: info,
      body: <String, Object?>{'settings': settings.toJson()},
    );
  }

  Future<TrainingPlans?> downloadTrainingPlans() async {
    final info = await _packageInfo();
    final response = await _send(
      method: 'GET',
      path: '/api/v1/training-plans',
      token: await _bearer(),
      info: info,
    );
    final TrainingPlans plans = TrainingPlans.fromApi(response['plans']);
    if (plans.isEmpty) {
      return null;
    }
    return plans;
  }

  Future<void> uploadTrainingPlans(TrainingPlans plans) async {
    if (plans.isEmpty) {
      return;
    }
    final info = await _packageInfo();
    await _send(
      method: 'PUT',
      path: '/api/v1/training-plans',
      token: await _bearer(),
      info: info,
      body: <String, Object?>{'plans': plans.toJson()},
    );
  }

  Future<String?> _bearer() async {
    var token = await _secureStore.readDeviceToken();
    if (token == null || token.isEmpty) {
      await register();
      token = await _secureStore.readDeviceToken();
    }
    return token;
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
      'PUT' => _client.put(uri, headers: headers, body: jsonEncode(body)),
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
