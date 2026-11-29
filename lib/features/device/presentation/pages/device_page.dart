import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/timer/presentation/widgets/timer_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DevicePage extends ConsumerWidget {
  const DevicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(advancedTimerProvider);
    final notifier = ref.read(advancedTimerProvider.notifier);
    final deviceId = ref.watch(installationIdProvider);
    final version = ref.watch(appVersionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: <Widget>[
          SwitchListTile(
            title: const Text('Sound'),
            value: timer.sound,
            onChanged: notifier.setSound,
          ),
          SwitchListTile(
            title: const Text('Vibration'),
            value: timer.vibrate,
            onChanged: notifier.setVibrate,
          ),
          TimerLeadStepper(
            seconds: timer.leadSeconds,
            enabled: timer.canEdit,
            onChanged: notifier.setLead,
          ),
          const Divider(),
          ListTile(
            title: const Text('Environment'),
            subtitle: Text(AppConfig.current.environment.name),
          ),
          ListTile(
            title: const Text('API'),
            subtitle: SelectableText(AppConfig.current.apiBaseUrl),
          ),
          ListTile(
            title: const Text('Device ID'),
            subtitle: _ValueText(value: deviceId),
          ),
          ListTile(
            title: const Text('App version'),
            subtitle: _ValueText(value: version),
          ),
        ],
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
