import 'dart:async';

import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/theme_mode_controller.dart';
import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _inset = EdgeInsets.symmetric(horizontal: 16);

const _languages = <_LanguageChoice>[
  _LanguageChoice(null),
  _LanguageChoice('en'),
  _LanguageChoice('sk'),
  _LanguageChoice('ru'),
  _LanguageChoice('ar'),
];

class _LanguageChoice {
  const _LanguageChoice(this.code);

  final String? code;

  String label(AppLocalizations l10n) {
    return switch (code) {
      'en' => 'English',
      'sk' => 'Slovenčina',
      'ru' => 'Русский',
      'ar' => 'العربية',
      _ => l10n.languageSystem,
    };
  }
}

class DevicePage extends ConsumerWidget {
  const DevicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(advancedTimerProvider);
    final notifier = ref.read(advancedTimerProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(localeProvider);
    final deviceId = ref.watch(installationIdProvider);
    final version = ref.watch(appVersionProvider);
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: l10n.appBarSettings,
        lightTitle: l10n.appBarSettings,
      ),
      body: ListView(
        padding: glassContentPadding(
          context,
          const EdgeInsets.symmetric(vertical: 8),
        ),
        children: <Widget>[
          _SectionTitle(l10n.appearance),
          Padding(
            padding: _inset,
            child: SegmentedButton<ThemeMode>(
              segments: <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text(l10n.light),
                  icon: const Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text(l10n.dark),
                  icon: const Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: <ThemeMode>{themeMode},
              onSelectionChanged: (Set<ThemeMode> selected) {
                unawaited(
                  ref.read(themeModeProvider.notifier).setMode(selected.first),
                );
              },
            ),
          ),
          _SectionTitle(l10n.language),
          for (final choice in _languages)
            ListTile(
              contentPadding: _inset,
              title: Text(choice.label(l10n)),
              trailing: choice.code == language?.languageCode
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                unawaited(
                  ref.read(localeProvider.notifier).setLanguage(choice.code),
                );
              },
            ),
          _SectionTitle(l10n.timerSection),
          SwitchListTile(
            contentPadding: _inset,
            title: Text(l10n.sound),
            value: timer.sound,
            onChanged: notifier.setSound,
          ),
          SwitchListTile(
            contentPadding: _inset,
            title: Text(l10n.vibration),
            value: timer.vibrate,
            onChanged: notifier.setVibrate,
          ),
          ListTile(
            contentPadding: _inset,
            title: Text(l10n.startCountdown(timer.leadSeconds)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  onPressed: timer.canEdit
                      ? () => notifier.setLead(timer.leadSeconds - 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  onPressed: timer.canEdit
                      ? () => notifier.setLead(timer.leadSeconds + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          _SectionTitle(l10n.deviceSection),
          ListTile(
            contentPadding: _inset,
            title: Text(l10n.environment),
            subtitle: Text(AppConfig.current.environment.name),
          ),
          ListTile(
            contentPadding: _inset,
            title: Text(l10n.api),
            subtitle: SelectableText(AppConfig.current.apiBaseUrl),
          ),
          ListTile(
            contentPadding: _inset,
            title: Text(l10n.deviceId),
            subtitle: _ValueText(value: deviceId),
          ),
          ListTile(
            contentPadding: _inset,
            title: Text(l10n.appVersion),
            subtitle: _ValueText(value: version),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: ColoredBox(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Text(
            label.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ValueText extends StatelessWidget {
  const _ValueText({required this.value});

  final AsyncValue<String> value;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (String text) => SelectableText(text),
      loading: () => Text(context.l10n.reading),
      error: (Object error, StackTrace stackTrace) =>
          Text(context.l10n.unavailable),
    );
  }
}
