import 'dart:async';

import 'package:fitness_challenge/app/theme/theme_preference_store.dart';
import 'package:fitness_challenge/features/backend/data/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final themePreferenceStoreProvider = Provider<ThemePreferenceStore>((Ref ref) {
  return ThemePreferenceStore(getApplicationDocumentsDirectory);
});

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  var _ready = false;
  var _saved = false;
  ThemeMode? _pending;

  @override
  ThemeMode build() {
    unawaited(_restore());
    return ThemeMode.dark;
  }

  Future<void> _restore() async {
    final store = ref.read(themePreferenceStoreProvider);
    final saved = await store.hasSaved();
    final stored = await store.load();
    if (!ref.mounted || _saved) {
      return;
    }
    _saved = saved;
    _ready = true;
    final ThemeMode? pending = _pending;
    if (!saved && pending != null) {
      _saved = true;
      state = pending;
      await store.save(pending);
      return;
    }
    state = stored;
  }

  /// Applies a theme that arrived from the server before this phone had one.
  Future<void> adoptRemote(ThemeMode mode) async {
    _pending = mode;
    if (!_ready || _saved) {
      return;
    }
    _saved = true;
    state = mode;
    await ref.read(themePreferenceStoreProvider).save(mode);
  }

  Future<void> setMode(ThemeMode mode) async {
    _saved = true;
    _ready = true;
    state = mode;
    await ref.read(themePreferenceStoreProvider).save(mode);
    ref.read(appSettingsPublisherProvider)(
      AppSettings(theme: mode == ThemeMode.light ? 'light' : 'dark'),
    );
  }
}
