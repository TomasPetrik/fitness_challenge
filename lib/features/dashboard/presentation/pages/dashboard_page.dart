import 'dart:async';

import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fitness Challenge')),
      body: ListView(
        children: <Widget>[
          const UpdateAvailableBanner(),
          ListTile(
            title: const Text('Training'),
            subtitle: const Text(
              'Record a session, then review the full chart',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(_chooseTraining(context)),
          ),
          const _FeatureTile(
            title: 'Heart rate',
            detail: 'Chest strap and the live five-minute chart',
            route: '/heart-rate',
          ),
          const _FeatureTile(
            title: 'Timer',
            detail: 'Work and rest rounds, countdown, and stopwatch',
            route: '/timer',
          ),
          const _FeatureTile(
            title: 'History',
            detail: 'Saved trainings and heart-rate export',
            route: '/history',
          ),
          const _FeatureTile(
            title: 'Settings',
            detail: 'Sound, vibration, countdown, and this device',
            route: '/device',
          ),
        ],
      ),
    );
  }
}

Future<void> _chooseTraining(BuildContext context) async {
  final kind = await showDialog<TrainingKind>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Choose training'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            FilledButton(
              onPressed: () => Navigator.of(context).pop(TrainingKind.gold),
              child: const Text('Fitness Challenge Gold'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(TrainingKind.emom),
              child: const Text('EMOM'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(TrainingKind.speedFit),
              child: const Text('Speed Fit'),
            ),
          ],
        ),
      );
    },
  );
  if (kind == null || !context.mounted) {
    return;
  }
  unawaited(context.push('/training', extra: kind));
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.title,
    required this.detail,
    required this.route,
  });

  final String title;
  final String detail;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(detail),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(route),
    );
  }
}
