import 'dart:async';

import 'package:fitness_challenge/app/locale/locale_preference_store.dart';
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
  @override
  Locale? build() {
    unawaited(_restore());
    return null;
  }

  Future<void> _restore() async {
    final code = await ref.read(localePreferenceStoreProvider).load();
    if (!ref.mounted) {
      return;
    }
    state = _locale(code);
  }

  Future<void> setLanguage(String? languageCode) async {
    state = _locale(languageCode);
    await ref.read(localePreferenceStoreProvider).save(languageCode);
  }

  Locale? _locale(String? code) {
    if (code == null || !LocalePreferenceStore.supported.contains(code)) {
      return null;
    }
    return Locale(code);
  }
}
