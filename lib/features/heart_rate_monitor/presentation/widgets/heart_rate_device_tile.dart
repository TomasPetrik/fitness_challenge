import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

class HeartRateDeviceTile extends StatelessWidget {
  const HeartRateDeviceTile({
    required this.device,
    required this.onConnect,
    required this.isConnecting,
    super.key,
  });

  final HeartRateDevice device;
  final VoidCallback? onConnect;
  final bool isConnecting;

  @override
  Widget build(BuildContext context) {
    final signal = device.signalStrength;
    return ListTile(
      title: Text(device.name),
      subtitle: Text(signal == null ? device.id : '${device.id} · $signal dBm'),
      trailing: isConnecting
          ? const CircularProgressIndicator()
          : FilledButton(
              onPressed: onConnect,
              child: Text(context.l10n.connect),
            ),
    );
  }
}
