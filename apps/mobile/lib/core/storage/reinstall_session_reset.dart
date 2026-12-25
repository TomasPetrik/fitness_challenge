import 'package:fitness_challenge/core/storage/secure_store.dart';

Future<void>? _inFlight;

/// Older builds stored the user session in Keychain, which survives uninstall.
/// Every launch deletes those leftover items. The live session is the sandbox
/// file, which a reinstall does not keep.
Future<void> resetUserSessionAfterReinstall() async {
  final Future<void>? pending = _inFlight;
  if (pending != null) {
    return pending;
  }
  final Future<void> run = SecureStore().purgeLegacyKeychainUserTokens();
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
