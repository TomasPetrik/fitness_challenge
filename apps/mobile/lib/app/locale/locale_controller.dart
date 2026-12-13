import 'dart:async';

import 'package:fitness_challenge/app/locale/locale_preference_store.dart';
import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final localePreferenceStoreProvider = Provider<LocalePreferenceStore>((
  Ref ref,
) {
  return LocalePreferenceStore(getApplicationDocumentsDirectory);
});

/// `null` follows the phone language. A value forces that language.
final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale?> {
  var _ready = false;
  var _saved = false;
  var _pending = false;
  String? _pendingCode;

  @override
  Locale? build() {
    unawaited(_restore());
    return null;
  }

  Future<void> _restore() async {
    final store = ref.read(localePreferenceStoreProvider);
    final saved = await store.hasSaved();
    final code = await store.load();
    if (!ref.mounted || _saved) {
      return;
    }
    _saved = saved;
    _ready = true;
    if (!saved && _pending) {
      _saved = true;
      state = _locale(_pendingCode);
      await store.save(_pendingCode);
      return;
    }
    state = _locale(code);
  }

  /// Applies a language that arrived from the server before this phone chose one.
  Future<void> adoptRemote(String? languageCode) async {
    _pending = true;
    _pendingCode = languageCode;
    if (!_ready || _saved) {
      return;
    }
    _saved = true;
    state = _locale(languageCode);
    await ref.read(localePreferenceStoreProvider).save(languageCode);
  }

  Future<void> setLanguage(String? languageCode) async {
    _saved = true;
    _ready = true;
    _pending = false;
    state = _locale(languageCode);
    await ref.read(localePreferenceStoreProvider).save(languageCode);
    ref.read(appSettingsPublisherProvider)(
      AppSettings(language: languageCode, languageChosen: true),
    );
  }

  Locale? _locale(String? code) {
    if (code == null || !LocalePreferenceStore.supported.contains(code)) {
      return null;
    }
    return Locale(code);
  }
}
