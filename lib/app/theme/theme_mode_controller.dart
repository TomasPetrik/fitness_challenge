import 'dart:async';

import 'package:fitness_challenge/app/theme/theme_preference_store.dart';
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
  @override
  ThemeMode build() {
    unawaited(_restore());
    return ThemeMode.dark;
  }

  Future<void> _restore() async {
    final stored = await ref.read(themePreferenceStoreProvider).load();
    if (!ref.mounted) {
      return;
    }
    state = stored;
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(themePreferenceStoreProvider).save(mode);
  }
}
