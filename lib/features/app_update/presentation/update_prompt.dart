import 'dart:async';

import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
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
    final message = state.policy.message.isEmpty
        ? l10n.updateAvailableBody
        : state.policy.message;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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

class UpdateRequiredPage extends ConsumerWidget {
  const UpdateRequiredPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appUpdateControllerProvider);
    final policy = state is AppUpdateRequired ? state.policy : null;
    final l10n = context.l10n;
    final message = policy == null || policy.message.isEmpty
        ? l10n.updateRequiredBody
        : policy.message;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Spacer(),
                Text(
                  l10n.updateRequired,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(message),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    unawaited(openUpdateLink(context, policy?.updateUrl ?? ''));
                  },
                  child: Text(l10n.updateApp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
