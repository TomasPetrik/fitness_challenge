import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/heart_rate_failure_text.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/current_heart_rate.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_skeleton.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/session_duration_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HeartRatePage extends ConsumerWidget {
  const HeartRatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(heartRateMonitorProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlassAppBar.tabs(
        darkSubtitle: 'Tréning',
        lightTitle: 'Tep',
        implyLeading: true,
      ),
      body: SafeArea(
        top: false,
        child: switch (state) {
          HeartRateMonitorChecking() ||
          HeartRateMonitorScanning() ||
          HeartRateMonitorConnecting() => const _BelowGlass(
            child: HeartRateSkeleton(showReadout: true),
          ),
          HeartRateMonitorLive(:final session) when session.latest == null =>
            const _BelowGlass(child: HeartRateSkeleton(showReadout: true)),
          HeartRateMonitorBluetoothOff() => const _Message(
            text: 'Bluetooth is off. Turn it on to read a chest strap.',
          ),
          HeartRateMonitorPermissionDenied() => const _PermissionMessage(),
          HeartRateMonitorLive() => const _LiveHeartRate(),
          HeartRateMonitorReady() ||
          HeartRateMonitorFailure() => const _IdleHeartRate(),
        },
      ),
    );
  }
}

class _PermissionMessage extends ConsumerWidget {
  const _PermissionMessage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text('Bluetooth permission is required to find a chest strap.'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              unawaited(
                ref.read(heartRateMonitorProvider.notifier).startScan(),
              );
            },
            child: const Text('Allow Bluetooth'),
          ),
        ],
      ),
    );
  }
}

/// Pins a non-scrolling block under the glass action bar.
class _BelowGlass extends StatelessWidget {
  const _BelowGlass({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: glassTopInset(context)),
      child: child,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(text));
  }
}

class _IdleHeartRate extends ConsumerWidget {
  const _IdleHeartRate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(heartRateMonitorProvider);
    return ListView(
      children: <Widget>[
        if (state is HeartRateMonitorFailure)
          Text(heartRateFailureText(state.failure))
        else
          const Text('No strap connected.'),
        const _HeartRateScaleControls(),
        const _SessionChart(),
        FilledButton(
          onPressed: () => context.push('/heart-rate/devices'),
          child: const Text('Find a strap'),
        ),
      ],
    );
  }
}

class _LiveHeartRate extends ConsumerWidget {
  const _LiveHeartRate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(heartRateMonitorProvider);
    if (state is! HeartRateMonitorLive) {
      return const SizedBox.shrink();
    }
    final latest = state.session.latest;
    final average = state.session.averageBpm;
    return ListView(
      children: <Widget>[
        Text(state.device.name),
        const Text('Connected'),
        if (state.device.sensorLocation != null)
          Text('Sensor ${_locationLabel(state.device.sensorLocation!)}'),
        const _HeartRateScaleControls(),
        CurrentHeartRate(bpm: state.session.latest?.bpm),
        _SessionChart(
          startedAt: state.connectedAt,
          samples: state.session.chartSamples,
        ),
        Text('Average ${average == null ? '--' : average.round().toString()}'),
        Text('Maximum ${state.session.maxBpm ?? '--'}'),
        Text('Minimum ${state.session.minBpm ?? '--'}'),
        SessionDurationText(connectedAt: state.connectedAt),
        if (latest != null) _MeasurementDetails(measurement: latest),
        FilledButton(
          onPressed: () {
            unawaited(ref.read(heartRateMonitorProvider.notifier).disconnect());
          },
          child: const Text('Disconnect'),
        ),
        FilledButton(
          onPressed: () => context.push('/heart-rate/devices'),
          child: const Text('Find a strap'),
        ),
      ],
    );
  }
}

class _MeasurementDetails extends StatelessWidget {
  const _MeasurementDetails({required this.measurement});

  final HeartRateMeasurement measurement;

  @override
  Widget build(BuildContext context) {
    final contact = measurement.sensorContactDetected;
    final energy = measurement.energyExpended;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (contact != null)
          Text(contact ? 'Strap contact detected' : 'No strap contact'),
        if (energy != null) Text('Energy $energy kJ'),
        if (measurement.rrIntervalsMs.isNotEmpty)
          Text('RR ${measurement.rrIntervalsMs.join(', ')} ms'),
      ],
    );
  }
}

String _locationLabel(HeartRateSensorLocation location) {
  return switch (location) {
    HeartRateSensorLocation.other => 'other',
    HeartRateSensorLocation.chest => 'chest',
    HeartRateSensorLocation.wrist => 'wrist',
    HeartRateSensorLocation.finger => 'finger',
    HeartRateSensorLocation.hand => 'hand',
    HeartRateSensorLocation.earLobe => 'ear lobe',
    HeartRateSensorLocation.foot => 'foot',
  };
}

class _HeartRateScaleControls extends ConsumerWidget {
  const _HeartRateScaleControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(heartRateProfileProvider);
    final zones = ref.watch(heartRateZonesProvider);
    final notifier = ref.read(heartRateProfileProvider.notifier);
    final resting = profile.restingBpm;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: <Widget>[
        const Text('Age'),
        IconButton(
          onPressed: () => notifier.setAge(profile.ageYears - 1),
          icon: const Icon(Icons.remove),
        ),
        Text('${profile.ageYears}'),
        IconButton(
          onPressed: () => notifier.setAge(profile.ageYears + 1),
          icon: const Icon(Icons.add),
        ),
        Text('Rest ${resting ?? '--'}'),
        IconButton(
          onPressed: resting == null
              ? null
              : () =>
                    notifier.setRestingBpm(resting <= 40 ? null : resting - 1),
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          onPressed: () => notifier.setRestingBpm((resting ?? 59) + 1),
          icon: const Icon(Icons.add),
        ),
        Text('Max ${zones.maxBpm}'),
      ],
    );
  }
}

class _SessionChart extends ConsumerWidget {
  const _SessionChart({
    this.startedAt,
    this.samples = const <HeartRateMeasurement>[],
  });

  final DateTime? startedAt;
  final List<HeartRateMeasurement> samples;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HeartRateChart(
      samples: samples,
      zones: ref.watch(heartRateZonesProvider),
      startedAt: startedAt,
    );
  }
}
