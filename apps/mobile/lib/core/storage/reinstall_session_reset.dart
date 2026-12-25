import 'dart:io';

import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:path_provider/path_provider.dart';

/// iOS Keychain keeps tokens after the app is deleted. Android backup can
/// restore the encrypted token files on the next install. A marker in the
/// app sandbox disappears with the uninstall, so a missing marker plus an
/// empty sandbox means this is a new install and the account must sign in
/// again. An upgrade still has sandbox files, so that launch only writes
/// the marker.
class ReinstallSessionReset {
  ReinstallSessionReset({
    required SecureStore store,
    required Future<File> Function() markerFile,
    required Future<bool> Function() hasLocalInstallData,
  }) : _store = store,
       _markerFile = markerFile,
       _hasLocalInstallData = hasLocalInstallData;

  factory ReinstallSessionReset.production({SecureStore? store}) {
    return ReinstallSessionReset(
      store: store ?? SecureStore(),
      markerFile: _productionMarkerFile,
      hasLocalInstallData: phoneHasLocalInstallData,
    );
  }

  final SecureStore _store;
  final Future<File> Function() _markerFile;
  final Future<bool> Function() _hasLocalInstallData;

  static const markerFileName = 'install_session';

  Future<void> apply() async {
    final File marker = await _markerFile();
    if (marker.existsSync()) {
      return;
    }
    if (!await _hasLocalInstallData()) {
      await _store.clearUserSession();
    }
    marker.parent.createSync(recursive: true);
    marker.writeAsStringSync('1', flush: true);
  }
}

Future<void>? _inFlight;

/// Runs once per process. [main] and the account bootstrap both await it
/// before any refresh token is read.
Future<void> resetUserSessionAfterReinstall() async {
  final Future<void>? pending = _inFlight;
  if (pending != null) {
    return pending;
  }
  final Future<void> run = ReinstallSessionReset.production().apply();
  _inFlight = run;
  try {
    await run;
  } on Object {
    if (identical(_inFlight, run)) {
      _inFlight = null;
    }
    rethrow;
  }
}

Future<File> _productionMarkerFile() async {
  final Directory support = await getApplicationSupportDirectory();
  return File('${support.path}/${ReinstallSessionReset.markerFileName}');
}

/// True when this sandbox already belongs to a previous launch of the app.
Future<bool> phoneHasLocalInstallData() async {
  if (directoryHasEntries(await getApplicationDocumentsDirectory())) {
    return true;
  }
  return directoryHasEntries(
    await getApplicationSupportDirectory(),
    ignoreNames: const <String>{ReinstallSessionReset.markerFileName},
  );
}

bool directoryHasEntries(
  Directory directory, {
  Set<String> ignoreNames = const <String>{},
}) {
  if (!directory.existsSync()) {
    return false;
  }
  for (final FileSystemEntity entity in directory.listSync(
    followLinks: false,
  )) {
    if (ignoreNames.contains(_entityName(entity))) {
      continue;
    }
    return true;
  }
  return false;
}

String _entityName(FileSystemEntity entity) {
  final String path = entity.path;
  final int slash = path.lastIndexOf(Platform.pathSeparator);
  if (slash == -1 || slash == path.length - 1) {
    return path;
  }
  return path.substring(slash + 1);
}
