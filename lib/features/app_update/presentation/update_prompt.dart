import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateAvailableBanner extends ConsumerWidget {
  const UpdateAvailableBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appUpdateControllerProvider);
    if (state is! AppUpdateAvailable) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final String note = _consoleNote(state.policy.message);
    final message = note.isEmpty ? l10n.updateAvailableBody : note;
    return Card(
      margin: const EdgeInsets.only(top: 12, bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.updateAvailable,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(message),
            Row(
              children: <Widget>[
                TextButton(
                  onPressed: () {
                    ref
                        .read(appUpdateControllerProvider.notifier)
                        .dismissSoft();
                  },
                  child: Text(l10n.later),
                ),
                TextButton(
                  onPressed: () {
                    unawaited(openUpdateLink(context, state.policy.updateUrl));
                  },
                  child: Text(l10n.update),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Small store link shown beside the installed version.
class UpdateAvailableLink extends ConsumerWidget {
  const UpdateAvailableLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appUpdateControllerProvider);
    if (state is! AppUpdateAvailable) {
      return const SizedBox.shrink();
    }
    final AppPalette palette = AppPalette.of(context);
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: palette.onSurfaceVariant,
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        textStyle: Theme.of(context).textTheme.labelMedium,
      ),
      onPressed: () {
        unawaited(openUpdateLink(context, state.policy.updateUrl));
      },
      child: Text(context.l10n.updateAvailable),
    );
  }
}

class UpdateRequiredPage extends ConsumerWidget {
  const UpdateRequiredPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appUpdateControllerProvider);
    final policy = state is AppUpdateRequired ? state.policy : null;
    final AppPalette palette = AppPalette.of(context);
    final bool night = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final String note = _consoleNote(policy?.message ?? '');
    final String installed = _marketingVersion(
      ref.watch(appVersionProvider).asData?.value ?? '',
    );
    final String target = policy?.latestVersion.trim() ?? '';
    final String step = installed.isEmpty || target.isEmpty
        ? ''
        : l10n.updateVersionStep(installed, target);
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Spacer(),
                Center(
                  child: _UpdateMark(night: night, palette: palette),
                ),
                if (step.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: night
                            ? palette.surfaceHigh
                            : palette.amber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Text(
                          step,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppFonts.body,
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: night ? palette.gold : palette.amber,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  l10n.updateRequired.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 32,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: palette.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.updateRequiredBody,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: palette.onSurfaceVariant,
                  ),
                ),
                if (note.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.surfaceLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        note,
                        textAlign: TextAlign.start,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: palette.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    textStyle: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontVariations: const <FontVariation>[
                            FontVariation('wght', 700),
                          ],
                          letterSpacing: 0.8,
                        ),
                  ),
                  onPressed: () {
                    unawaited(openUpdateLink(context, policy?.updateUrl ?? ''));
                  },
                  icon: const Icon(Icons.system_update_alt, size: 24),
                  label: Text(l10n.updateApp.toUpperCase()),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdateMark extends StatelessWidget {
  const _UpdateMark({required this.night, required this.palette});

  final bool night;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: night ? palette.surfaceHigh : palette.amber,
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.amber.withValues(alpha: night ? 0.28 : 0.18),
            blurRadius: 24,
          ),
        ],
      ),
      child: SizedBox(
        width: 88,
        height: 88,
        child: Icon(
          Icons.system_update_alt,
          size: 40,
          color: night ? palette.amber : palette.onAmber,
        ),
      ),
    );
  }
}

/// Package info is `1.0.0 (1)`. The update chip shows the version name only.
String _marketingVersion(String installed) {
  final RegExpMatch? match = RegExp(
    r'^(\d+(?:\.\d+)*)',
  ).firstMatch(installed.trim());
  return match?.group(1) ?? '';
}

/// The API used to fill an empty console field with these sentences.
String _consoleNote(String message) {
  final String note = message.trim();
  const Set<String> filledIn = <String>{
    'Please update Fitness Challenge to keep using the app.',
    'A newer version of Fitness Challenge is available.',
  };
  if (note.isEmpty || filledIn.contains(note)) {
    return '';
  }
  return note;
}

Future<void> openUpdateLink(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.updateLinkMissing)));
    }
    return;
  }
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.couldNotOpen(url))));
  }
}
