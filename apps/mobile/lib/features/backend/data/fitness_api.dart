import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/network/api_exception.dart';
import 'package:fitness_challenge/core/network/fitness_rest_client.dart';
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
import 'package:package_info_plus/package_info_plus.dart';

export 'package:fitness_challenge/core/network/api_exception.dart';

class RemoteAppConfig {
  const RemoteAppConfig({
    required this.update,
    required this.access,
    required this.catalogEpoch,
  });

  final UpdatePolicy update;
  final AccessForce access;

  /// Bumps when any active product row changes; see `GET /api/v1/app/config`.
  final int catalogEpoch;
}

class FitnessApi {
  FitnessApi({
    required FitnessRestClient client,
    required SecureStore secureStore,
    required DeviceInstallation installation,
    required DeviceInfoSource deviceInfo,
    required Future<PackageInfo> Function() packageInfo,
  }) : _client = client,
       _secureStore = secureStore,
       _installation = installation,
       _deviceInfo = deviceInfo,
       _packageInfo = packageInfo;

  final FitnessRestClient _client;
  final SecureStore _secureStore;
  final DeviceInstallation _installation;
  final DeviceInfoSource _deviceInfo;
  final Future<PackageInfo> Function() _packageInfo;
  Future<void>? _registering;
  var _deviceKnown = false;
  var _registeredThisProcess = false;

  /// True after registration when this device id already existed on the server.
  ///
  /// The first launch creates the row and this stays false. A later launch,
  /// including a reinstall of the same phone, is the moment settings can load.
  Future<bool> deviceAlreadyKnown() async {
    await register();
    return _deviceKnown;
  }

  Future<void> register() {
    if (_registeredThisProcess) {
      return Future<void>.value();
    }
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
    final response = await _map(
      _client.register(<String, dynamic>{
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
      }),
    );
    final issued = response['device_token'];
    if (issued is String && issued.isNotEmpty) {
      await _secureStore.writeDeviceToken(issued);
    }
    _deviceKnown = response['created'] == false;
    _registeredThisProcess = true;
  }

  Future<RemoteAppConfig> fetchRemoteConfig() async {
    final info = await _packageInfo();
    final platform = Platform.isIOS ? 'ios' : 'android';
    final build = int.tryParse(info.buildNumber) ?? 0;
    await _bearer();
    final response = await _map(
      _client.appConfig(platform: platform, build: build),
    );
    final update = response['update'];
    final policy = update is Map
        ? UpdatePolicy.fromJson(Map<String, Object?>.from(update))
        : UpdatePolicy(
            status: UpdateStatus.none,
            minSupportedBuild: 0,
            latestBuild: build,
          );
    final mode = accessForceFromJson(response['access']);
    final Object? epochRaw = response['catalog_epoch'];
    final int catalogEpoch = switch (epochRaw) {
      int value => value,
      num value => value.toInt(),
      String value => int.tryParse(value) ?? 0,
      _ => 0,
    };
    return RemoteAppConfig(
      update: policy,
      access: mode,
      catalogEpoch: catalogEpoch,
    );
  }

  Future<List<SavedTraining>> download() async {
    await _bearer();
    return readAllTrainingPages((String? cursor) {
      return fetchTrainingPage(cursor: cursor, omitSamples: false);
    });
  }

  Future<Map<String, Object?>> fetchTrainingPage({
    String? cursor,
    bool omitSamples = false,
  }) async {
    await _bearer();
    final String? page = cursor != null && cursor.isNotEmpty ? cursor : null;
    return _map(
      _client.trainings(
        limit: trainingPageSize,
        cursor: page,
        omitSamples: omitSamples ? true : null,
      ),
    );
  }

  Future<SavedTraining?> fetchTraining(String clientId) async {
    await _bearer();
    final Map<String, Object?> response = await _map(_client.training(clientId));
    final Object? raw = response['training'];
    if (raw is Map) {
      return trainingFromApi(Map<String, Object?>.from(raw));
    }
    return null;
  }

  Future<void> upload(List<SavedTraining> trainings) async {
    if (trainings.isEmpty) {
      return;
    }
    await _bearer();
    for (var start = 0; start < trainings.length; start += 20) {
      final int end = start + 20 > trainings.length
          ? trainings.length
          : start + 20;
      await _map(
        _client.uploadTrainings(<String, dynamic>{
          'trainings': <Map<String, Object>>[
            for (final SavedTraining training in trainings.sublist(start, end))
              trainingPayload(training),
          ],
        }),
      );
    }
  }

  Future<AthleteProfile?> downloadProfile() async {
    final RemoteProfile report = await downloadProfileReport();
    // Onboarding belongs to the account. A copy tied only to this phone is
    // not a reason to skip the form.
    return report.source == 'user' ? report.profile : null;
  }

  Future<RemoteProfile> downloadProfileReport() async {
    await register();
    await _bearer();
    final Map<String, Object?> response = await _map(_client.profile());
    final Object? source = response['source'];
    return RemoteProfile(
      profile: profileFromApi(response['profile']),
      source: source is String ? source : 'none',
    );
  }

  Future<void> uploadProfile(
    AthleteProfile profile, {
    bool replaceUser = false,
  }) async {
    await _bearer();
    await _map(
      _client.uploadProfile(<String, dynamic>{
        'profile': profileToApi(profile),
        'replace_user': replaceUser,
      }),
    );
  }

  Future<void> supersede(List<String> keepIds) async {
    await _bearer();
    await _map(
      _client.supersede(<String, dynamic>{'keep_ids': keepIds}),
    );
  }

  Future<void> restoreArchive() async {
    await _bearer();
    await _map(_client.restoreTrainings(<String, dynamic>{}));
  }

  Future<int> archiveCount() async {
    await _bearer();
    final Map<String, Object?> response = await _map(_client.trainingArchive());
    final Object? count = response['count'];
    return count is int ? count : 0;
  }

  Future<AppSettings?> downloadSettings() async {
    await _bearer();
    final response = await _map(_client.settings());
    return AppSettings.fromApi(response['settings']);
  }

  Future<void> uploadSettings(AppSettings settings) async {
    if (settings.isEmpty) {
      return;
    }
    await _bearer();
    await _map(
      _client.uploadSettings(<String, dynamic>{'settings': settings.toJson()}),
    );
  }

  Future<TrainingPlans?> downloadTrainingPlans() async {
    await _bearer();
    final response = await _map(_client.trainingPlans());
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
    await _bearer();
    await _map(
      _client.uploadTrainingPlans(<String, dynamic>{'plans': plans.toJson()}),
    );
  }

  Future<void> uploadApiCallLogs(List<Map<String, Object?>> entries) async {
    if (entries.isEmpty) {
      return;
    }
    await _bearer();
    await _map(
      _client.uploadApiCallLogs(<String, dynamic>{
        'entries': entries,
      }),
    );
  }

  Future<void> deleteApiCallLogs() async {
    await _bearer();
    await _map(_client.deleteApiCallLogs());
  }

  Future<String?> _bearer() async {
    var token = await _secureStore.readDeviceToken();
    if (token == null || token.isEmpty) {
      await register();
      token = await _secureStore.readDeviceToken();
    }
    return token;
  }

  Future<Map<String, Object?>> _map(Future<dynamic> request) async {
    try {
      final Object? raw = await request;
      if (raw is! Map) {
        return <String, Object?>{};
      }
      return Map<String, Object?>.from(raw);
    } on DioException catch (error) {
      final Object? cause = error.error;
      if (cause is ApiRejected) {
        throw cause;
      }
      throw const ApiRejected();
    }
  }
}

/// A profile read from the server, with where it came from.
///
/// `user` is the account. `device` is only this phone's server copy.
/// `none` means the account has no profile yet.
final class RemoteProfile {
  const RemoteProfile({required this.profile, required this.source});

  final AthleteProfile? profile;
  final String source;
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
