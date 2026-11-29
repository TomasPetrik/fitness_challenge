import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fitness Challenge')),
      body: ListView(
        children: const <Widget>[
          UpdateAvailableBanner(),
          _FeatureTile(
            title: 'Training',
            detail: 'Record a session, then review the full chart',
            route: '/training',
          ),
          _FeatureTile(
            title: 'Heart rate',
            detail: 'Chest strap and the live five-minute chart',
            route: '/heart-rate',
          ),
          _FeatureTile(
            title: 'Timer',
            detail: 'Work and rest rounds, countdown, and stopwatch',
            route: '/timer',
          ),
          _FeatureTile(
            title: 'History',
            detail: 'Saved trainings and heart-rate export',
            route: '/history',
          ),
          _FeatureTile(
            title: 'Settings',
            detail: 'Sound, vibration, countdown, and this device',
            route: '/device',
          ),
        ],
      ),
    );
  }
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
