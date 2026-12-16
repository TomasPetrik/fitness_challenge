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
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HeartRatePage extends ConsumerWidget {
  const HeartRatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(heartRateMonitorProvider);
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: l10n.appBarHeartRate,
        lightTitle: l10n.appBarHeartRate,
        implyLeading: true,
      ),
      body: SafeArea(
        top: false,
        child: switch (state) {
          HeartRateMonitorChecking() ||
          HeartRateMonitorScanning() ||
          HeartRateMonitorConnecting() ||
          HeartRateMonitorReconnecting() => const _BelowGlass(
            child: HeartRateSkeleton(showReadout: true),
          ),
          HeartRateMonitorLive(:final session) when session.latest == null =>
            const _BelowGlass(child: HeartRateSkeleton(showReadout: true)),
          HeartRateMonitorBluetoothOff() => _Message(
            text: l10n.bluetoothOffLong,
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
          Text(context.l10n.bluetoothPermissionBody),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              unawaited(
                ref.read(heartRateMonitorProvider.notifier).startScan(),
              );
            },
            child: Text(context.l10n.allowBluetooth),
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
    final l10n = context.l10n;
    return ListView(
      children: <Widget>[
        if (state is HeartRateMonitorFailure)
          Text(heartRateFailureText(l10n, state.failure))
        else
          Text(l10n.noStrapConnected),
        const _HeartRateScaleControls(),
        const _SessionChart(),
        FilledButton(
          onPressed: () => context.push('/heart-rate/devices'),
          child: Text(l10n.findStrap),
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
    final l10n = context.l10n;
    return ListView(
      children: <Widget>[
        Text(_strapName(l10n, state.device.name)),
        Text(l10n.connected),
        if (state.device.sensorLocation != null)
          Text(
            l10n.sensorLocation(
              _locationLabel(l10n, state.device.sensorLocation!),
            ),
          ),
        const _HeartRateScaleControls(),
        CurrentHeartRate(bpm: state.session.latest?.bpm),
        _SessionChart(
          startedAt: state.connectedAt,
          samples: state.session.chartSamples,
        ),
        Text(
          l10n.averageBpm(average == null ? '--' : average.round().toString()),
        ),
        Text(l10n.maximumBpm('${state.session.maxBpm ?? '--'}')),
        Text(l10n.minimumBpm('${state.session.minBpm ?? '--'}')),
        SessionDurationText(connectedAt: state.connectedAt),
        if (latest != null) _MeasurementDetails(measurement: latest),
        FilledButton(
          onPressed: () {
            unawaited(ref.read(heartRateMonitorProvider.notifier).disconnect());
          },
          child: Text(l10n.disconnect),
        ),
        FilledButton(
          onPressed: () => context.push('/heart-rate/devices'),
          child: Text(l10n.findStrap),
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
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (contact != null)
          Text(contact ? l10n.strapContact : l10n.noStrapContact),
        if (energy != null) Text(l10n.energyKj(energy)),
        if (measurement.rrIntervalsMs.isNotEmpty)
          Text(l10n.rrIntervals(measurement.rrIntervalsMs.join(', '))),
      ],
    );
  }
}

String _strapName(AppLocalizations l10n, String name) {
  return name == 'Unknown strap' ? l10n.unknownStrap : name;
}

String _locationLabel(AppLocalizations l10n, HeartRateSensorLocation location) {
  return switch (location) {
    HeartRateSensorLocation.other => l10n.locationOther,
    HeartRateSensorLocation.chest => l10n.locationChest,
    HeartRateSensorLocation.wrist => l10n.locationWrist,
    HeartRateSensorLocation.finger => l10n.locationFinger,
    HeartRateSensorLocation.hand => l10n.locationHand,
    HeartRateSensorLocation.earLobe => l10n.locationEar,
    HeartRateSensorLocation.foot => l10n.locationFoot,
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
    final l10n = context.l10n;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: <Widget>[
        Text(l10n.age),
        IconButton(
          onPressed: () => notifier.setAge(profile.ageYears - 1),
          icon: const Icon(Icons.remove),
        ),
        Text('${profile.ageYears}'),
        IconButton(
          onPressed: () => notifier.setAge(profile.ageYears + 1),
          icon: const Icon(Icons.add),
        ),
        Text(l10n.restBpm('${resting ?? '--'}')),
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
        Text(l10n.maxHr('${zones.maxBpm}')),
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
