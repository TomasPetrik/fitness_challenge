import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/theme_mode_controller.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/app/widgets/settings_section.dart';
import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/device/presentation/widgets/language_setting.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

const _privacyPolicyUrl = 'https://fitness.petrixon.com/privacy.html';
const _termsOfUseUrl = 'https://fitness.petrixon.com/terms.html';

Future<void> _openLegal(BuildContext context, String url) async {
  final Uri? uri = Uri.tryParse(url);
  final bool opened =
      uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.couldNotOpen(url))));
  }
}

class DevicePage extends ConsumerWidget {
  const DevicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(advancedTimerProvider);
    final notifier = ref.read(advancedTimerProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final units = ref.watch(measurementSystemProvider);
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
          const EdgeInsets.fromLTRB(0, 8, 0, 96),
        ),
        children: <Widget>[
          SettingsSectionTitle(l10n.connectedDevices),
          const _SavedStraps(),
          SettingsSectionTitle(l10n.trainingPreferencesSection),
          SwitchListTile(
            contentPadding: settingsRowInset,
            title: Text(l10n.sound),
            value: timer.sound,
            onChanged: notifier.setSound,
          ),
          ListTile(
            contentPadding: settingsRowInset,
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
          SettingsSectionTitle(l10n.preferencesSection),
          Padding(
            padding: settingsRowInset.add(
              const EdgeInsets.only(top: settingsSectionGap),
            ),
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
          Padding(
            padding: settingsRowInset.add(
              const EdgeInsets.only(top: settingsSectionGap),
            ),
            child: SegmentedButton<MeasurementSystem>(
              segments: <ButtonSegment<MeasurementSystem>>[
                ButtonSegment<MeasurementSystem>(
                  value: MeasurementSystem.metric,
                  label: Text('${l10n.metric} · kg'),
                ),
                ButtonSegment<MeasurementSystem>(
                  value: MeasurementSystem.imperial,
                  label: Text('${l10n.imperial} · lb'),
                ),
              ],
              selected: <MeasurementSystem>{units},
              onSelectionChanged: (Set<MeasurementSystem> selected) {
                unawaited(
                  ref
                      .read(measurementSystemProvider.notifier)
                      .setSystem(selected.first),
                );
              },
            ),
          ),
          const LanguageSettingTile(),
          SettingsSectionTitle(l10n.aboutTheAppSection),
          ListTile(
            contentPadding: settingsRowInset,
            title: Text(l10n.appVersion),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _ValueText(value: version),
                const UpdateAvailableLink(),
              ],
            ),
          ),
          _DeviceIdTile(deviceId: deviceId),
          if (AppConfig.current.environment != AppEnvironment.prod) ...<Widget>[
            ListTile(
              contentPadding: settingsRowInset,
              title: Text(l10n.environment),
              subtitle: Text(AppConfig.current.environment.name),
            ),
            ListTile(
              contentPadding: settingsRowInset,
              title: Text(l10n.api),
              subtitle: SelectableText(AppConfig.current.apiBaseUrl),
            ),
            ListTile(
              contentPadding: settingsRowInset,
              title: Text(l10n.paywallPage),
              trailing: settingsChevron(context),
              onTap: () {
                unawaited(context.push('/settings/paywall'));
              },
            ),
          ],
          SettingsSectionTitle(l10n.legalSection),
          ListTile(
            contentPadding: settingsRowInset,
            title: Text(l10n.privacyPolicy),
            trailing: Icon(
              Icons.open_in_new,
              color: AppPalette.of(context).gold,
            ),
            onTap: () {
              unawaited(_openLegal(context, _privacyPolicyUrl));
            },
          ),
          ListTile(
            contentPadding: settingsRowInset,
            title: Text(l10n.termsOfUse),
            trailing: Icon(
              Icons.open_in_new,
              color: AppPalette.of(context).gold,
            ),
            onTap: () {
              unawaited(_openLegal(context, _termsOfUseUrl));
            },
          ),
        ],
      ),
    );
  }
}

class _DeviceIdTile extends StatelessWidget {
  const _DeviceIdTile({required this.deviceId});

  final AsyncValue<String> deviceId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextStyle? subtle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return deviceId.when(
      data: (String id) => ListTile(
        contentPadding: settingsRowInset,
        title: Text(l10n.deviceId, style: subtle),
        subtitle: SelectableText(id, style: subtle),
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: id));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.deviceIdCopied)),
            );
          }
        },
      ),
      loading: () => ListTile(
        contentPadding: settingsRowInset,
        title: Text(l10n.deviceId, style: subtle),
        subtitle: Text(l10n.reading, style: subtle),
      ),
      error: (_, _) => ListTile(
        contentPadding: settingsRowInset,
        title: Text(l10n.deviceId, style: subtle),
        subtitle: Text(l10n.unavailable, style: subtle),
      ),
    );
  }
}

class _SavedStraps extends ConsumerWidget {
  const _SavedStraps();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final HeartRateMonitorState monitor = ref.watch(heartRateMonitorProvider);
    final HeartRateDevice? live = switch (monitor) {
      HeartRateMonitorLive(:final device) => device,
      _ => null,
    };
    final List<SavedStrap> saved = switch (ref.watch(savedStrapsProvider)) {
      AsyncData<List<SavedStrap>>(:final value) => value,
      _ => const <SavedStrap>[],
    };
    final List<SavedStrap> straps = _withLive(saved, live);
    return Column(
      children: <Widget>[
        for (final SavedStrap strap in straps)
          ListTile(
            contentPadding: settingsRowInset,
            title: Text(_strapLabel(l10n, strap, live)),
            subtitle: strap.id == live?.id ? Text(l10n.deviceConnected) : null,
            trailing: settingsChevron(context),
            onTap: () => _openStrap(context, ref, strap, live),
          ),
        ListTile(
          contentPadding: settingsRowInset,
          leading: const Icon(Icons.add),
          title: Text(l10n.addDevice),
          onTap: () {
            unawaited(context.push('/heart-rate/devices'));
          },
        ),
      ],
    );
  }

  void _openStrap(
    BuildContext context,
    WidgetRef ref,
    SavedStrap strap,
    HeartRateDevice? live,
  ) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final String name = _strapLabel(l10n, strap, live);
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        backgroundColor: palette.surfaceLow,
        builder: (BuildContext sheetContext) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      name,
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.link_off, color: palette.rest),
                    title: Text(sheetContext.l10n.removePairing),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(
                        ref
                            .read(heartRateMonitorProvider.notifier)
                            .removePairing(strap.id),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

List<SavedStrap> _withLive(List<SavedStrap> saved, HeartRateDevice? live) {
  if (live == null || saved.any((SavedStrap strap) => strap.id == live.id)) {
    return saved;
  }
  return <SavedStrap>[SavedStrap(id: live.id, name: live.name), ...saved];
}

String _strapLabel(
  AppLocalizations l10n,
  SavedStrap strap,
  HeartRateDevice? live,
) {
  if (strap.name.isNotEmpty) {
    return strap.name;
  }
  if (live != null && live.id == strap.id && live.name.isNotEmpty) {
    return live.name;
  }
  return l10n.savedStrapName;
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