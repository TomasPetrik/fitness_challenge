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
import 'package:fitness_challenge/features/backend/data/training_upload_outcome.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/device/data/device_info_source.dart';
import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:fitness_challenge/features/entry/data/entry_history_compute.dart';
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
    required FitnessRestClient userClient,
    required SecureStore secureStore,
    required DeviceInstallation installation,
    required DeviceInfoSource deviceInfo,
    required Future<PackageInfo> Function() packageInfo,
  }) : _client = client,
       _userClient = userClient,
       _secureStore = secureStore,
       _installation = installation,
       _deviceInfo = deviceInfo,
       _packageInfo = packageInfo;

  final FitnessRestClient _client;
  final FitnessRestClient _userClient;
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
    await releaseAccountIfGuest();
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

  Future<AccountTrainings> download() async {
    if (!await _signedIn()) {
      return (
        trainings: const <SavedTraining>[],
        digests: const <String, String>{},
      );
    }
    final Map<String, String> digests = <String, String>{};
    final List<SavedTraining> trainings = await readAllTrainingPages((
      String? cursor,
    ) async {
      final Map<String, Object?> page = await fetchTrainingPage(
        cursor: cursor,
        omitSamples: false,
      );
      digests.addAll(trainingDigestsOf(page));
      return page;
    });
    return (trainings: trainings, digests: digests);
  }

  Future<Map<String, Object?>> fetchTrainingPage({
    String? cursor,
    bool omitSamples = false,
  }) async {
    if (!await _signedIn()) {
      return <String, Object?>{'trainings': <Object>[]};
    }
    final String? page = cursor != null && cursor.isNotEmpty ? cursor : null;
    return _map(
      _userClient.trainings(
        limit: trainingPageSize,
        cursor: page,
        omitSamples: omitSamples ? true : null,
      ),
    );
  }

  Future<SavedTraining?> fetchTraining(String clientId) async {
    if (!await _signedIn()) {
      return null;
    }
    final Map<String, Object?> response = await _map(
      _userClient.training(clientId),
    );
    final Object? raw = response['training'];
    if (raw is Map) {
      return trainingFromApi(Map<String, Object?>.from(raw));
    }
    return null;
  }

  Future<List<TrainingUploadOutcome>> upload(
    List<SavedTraining> trainings,
  ) async {
    if (trainings.isEmpty) {
      return const <TrainingUploadOutcome>[];
    }
    if (!await _signedIn()) {
      return const <TrainingUploadOutcome>[];
    }
    final List<TrainingUploadOutcome> outcomes = <TrainingUploadOutcome>[];
    for (var start = 0; start < trainings.length; start += 20) {
      final int end = start + 20 > trainings.length
          ? trainings.length
          : start + 20;
      final Map<String, Object?> response = await _map(
        _userClient.uploadTrainings(<String, dynamic>{
          'trainings': <Map<String, Object>>[
            for (final SavedTraining training in trainings.sublist(start, end))
              trainingPayload(training),
          ],
        }),
      );
      outcomes.addAll(uploadOutcomesFromResponse(response));
    }
    return outcomes;
  }

  Future<AthleteProfile?> downloadProfile() async {
    final RemoteProfile report = await downloadProfileReport();
    // Onboarding belongs to the account. A copy tied only to this phone is
    // not a reason to skip the form.
    return report.source == 'user' ? report.profile : null;
  }

  Future<RemoteProfile> downloadProfileReport() async {
    if (!await _signedIn()) {
      return const RemoteProfile(profile: null, source: 'none');
    }
    final Map<String, Object?> response = await _map(_userClient.profile());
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
    if (!await _signedIn()) {
      return;
    }
    await _map(
      _userClient.uploadProfile(<String, dynamic>{
        'profile': profileToApi(profile),
        'replace_user': replaceUser,
      }),
    );
  }

  Future<void> supersede(List<String> keepIds) async {
    if (!await _signedIn()) {
      return;
    }
    await _map(_userClient.supersede(<String, dynamic>{'keep_ids': keepIds}));
  }

  Future<AppSettings?> downloadSettings() async {
    if (!await _signedIn()) {
      return null;
    }
    final response = await _map(_userClient.settings());
    return AppSettings.fromApi(response['settings']);
  }

  Future<void> uploadSettings(AppSettings settings) async {
    if (settings.isEmpty) {
      return;
    }
    if (!await _signedIn()) {
      return;
    }
    await _map(
      _userClient.uploadSettings(<String, dynamic>{
        'settings': settings.toJson(),
      }),
    );
  }

  Future<TrainingPlans?> downloadTrainingPlans() async {
    if (!await _signedIn()) {
      return null;
    }
    final response = await _map(_userClient.trainingPlans());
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
    if (!await _signedIn()) {
      return;
    }
    await _map(
      _userClient.uploadTrainingPlans(<String, dynamic>{
        'plans': plans.toJson(),
      }),
    );
  }

  Future<void> uploadApiCallLogs(List<Map<String, Object?>> entries) async {
    if (entries.isEmpty) {
      return;
    }
    await _bearer();
    await _map(
      _client.uploadApiCallLogs(<String, dynamic>{'entries': entries}),
    );
  }

  Future<void> deleteApiCallLogs() async {
    await _bearer();
    await _map(_client.deleteApiCallLogs());
  }

  /// A reinstall keeps the phone token and drops the user session. The server
  /// still links that phone to the previous account until this call.
  ///
  /// It takes turns with a sign-in, because the server ends every session of
  /// this phone, also one that was opened a moment ago.
  Future<void> releaseAccountIfGuest() {
    return _secureStore.changeSession(() async {
      if (await _signedIn()) {
        return;
      }
      try {
        await _map(_client.releaseAccount());
      } on Object {
        // The next config read tries again.
      }
    });
  }

  Future<bool> _signedIn() async {
    final String? refresh = await _secureStore.readRefreshToken();
    return refresh != null && refresh.isNotEmpty;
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
      throw ApiRejected();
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

/// The trainings of an account, and the digest the server has for each id.
typedef AccountTrainings = ({
  List<SavedTraining> trainings,
  Map<String, String> digests,
});

/// Digests in one page of the training list, by training id.
Map<String, String> trainingDigestsOf(Map<String, Object?> page) {
  final Object? rows = page['trainings'];
  return <String, String>{
    if (rows is List)
      for (final Object? row in rows)
        if (row case {
          'id': final String id,
          'sync_digest': final String digest,
        } when digest.isNotEmpty)
          id: digest,
  };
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
  final pages = <Map<String, Object?>>[];
  final seen = <String>{};
  String? cursor;
  for (var page = 0; page < 1000; page++) {
    final Map<String, Object?> response;
    try {
      response = await fetch(cursor);
    } on Object {
      if (pages.isEmpty) {
        rethrow;
      }
      return parseTrainingPagesInBackground(pages);
    }
    pages.add(response);
    final next = response['next_cursor'];
    if (next is! String || next.isEmpty || !seen.add(next)) {
      return parseTrainingPagesInBackground(pages);
    }
    cursor = next;
  }
  return parseTrainingPagesInBackground(pages);
}
