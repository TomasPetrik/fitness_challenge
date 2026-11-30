import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/theme_mode_controller.dart';
import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _inset = EdgeInsets.symmetric(horizontal: 16);

class DevicePage extends ConsumerWidget {
  const DevicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(advancedTimerProvider);
    final notifier = ref.read(advancedTimerProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final deviceId = ref.watch(installationIdProvider);
    final version = ref.watch(appVersionProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlassAppBar.tabs(
        darkSubtitle: 'Nastavenia',
        lightTitle: 'Nastavenia',
      ),
      body: ListView(
        padding: glassContentPadding(
          context,
          const EdgeInsets.symmetric(vertical: 8),
        ),
        children: <Widget>[
          const _SectionTitle('Appearance'),
          Padding(
            padding: _inset,
            child: SegmentedButton<ThemeMode>(
              segments: const <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode_outlined),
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
          const _SectionTitle('Timer'),
          SwitchListTile(
            contentPadding: _inset,
            title: const Text('Sound'),
            value: timer.sound,
            onChanged: notifier.setSound,
          ),
          SwitchListTile(
            contentPadding: _inset,
            title: const Text('Vibration'),
            value: timer.vibrate,
            onChanged: notifier.setVibrate,
          ),
          ListTile(
            contentPadding: _inset,
            title: Text('Start countdown ${timer.leadSeconds} s'),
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
          const _SectionTitle('Device'),
          ListTile(
            contentPadding: _inset,
            title: const Text('Environment'),
            subtitle: Text(AppConfig.current.environment.name),
          ),
          ListTile(
            contentPadding: _inset,
            title: const Text('API'),
            subtitle: SelectableText(AppConfig.current.apiBaseUrl),
          ),
          ListTile(
            contentPadding: _inset,
            title: const Text('Device ID'),
            subtitle: _ValueText(value: deviceId),
          ),
          ListTile(
            contentPadding: _inset,
            title: const Text('App version'),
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
      loading: () => const Text('Reading…'),
      error: (Object error, StackTrace stackTrace) => const Text('Unavailable'),
    );
  }
}
