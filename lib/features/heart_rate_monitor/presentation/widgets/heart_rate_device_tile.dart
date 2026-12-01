import 'package:fitness_challenge/app/theme/app_theme.dart';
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
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: _cardDecoration(palette),
      child: Material(
        color: const Color(0x00000000),
        child: InkWell(
          onTap: onConnect,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                _SensorGlyph(
                  icon: Icons.favorite,
                  color: palette.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        device.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _headline(palette.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(text: l10n.strapId(device.id)),
                            TextSpan(
                              text: '  •  ',
                              style: _body(palette.outline),
                            ),
                            TextSpan(
                              text: l10n.bleHr.toUpperCase(),
                              style: _label(palette.onSurfaceVariant),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _id(palette.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                HeartRateSignalMeter(dbm: device.signalStrength),
                const SizedBox(width: 8),
                StrapActionButton(
                  label: l10n.connect,
                  busy: isConnecting,
                  onPressed: onConnect,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SavedStrapCard extends StatelessWidget {
  const SavedStrapCard({
    required this.device,
    required this.inRange,
    required this.connecting,
    required this.connected,
    required this.onConnect,
    required this.onOpen,
    super.key,
  });

  final HeartRateDevice device;
  final bool inRange;
  final bool connecting;
  final bool connected;
  final VoidCallback? onConnect;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final name = device.name.isEmpty ? l10n.savedStrapName : device.name;
    final status = connected
        ? l10n.connected
        : connecting
        ? l10n.connecting
        : inRange
        ? l10n.strapReady
        : l10n.savedStrapWaiting;
    return DecoratedBox(
      decoration: _cardDecoration(palette),
      child: Material(
        color: const Color(0x00000000),
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: <Widget>[
              const Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: _AmberStripe(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _SensorGlyph(
                          icon: Icons.monitor_heart,
                          color: palette.rest,
                          large: true,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                name.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _headline(palette.onSurface),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.strapId(device.id),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _id(palette.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        HeartRateSignalMeter(dbm: device.signalStrength),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: <Widget>[
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: inRange || connected
                                    ? palette.amber
                                    : palette.outline,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox(width: 8, height: 8),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                status.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _compact(palette.onSurface),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!connected && (inRange || connecting)) ...<Widget>[
                      const SizedBox(height: 16),
                      StrapActionButton(
                        label: connecting
                            ? l10n.connecting
                            : l10n.connectSensor,
                        prominent: true,
                        busy: connecting,
                        onPressed: inRange && !connecting ? onConnect : null,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmberStripe extends StatelessWidget {
  const _AmberStripe();

  @override
  Widget build(BuildContext context) {
    final amber = AppPalette.of(context).amber;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: amber,
        boxShadow: <BoxShadow>[
          BoxShadow(color: amber.withValues(alpha: 0.5), blurRadius: 8),
        ],
      ),
      child: const SizedBox(width: 6),
    );
  }
}

class HeartRateSignalMeter extends StatelessWidget {
  const HeartRateSignalMeter({required this.dbm, super.key});

  final int? dbm;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final bars = signalBars(dbm);
    final ink = bars >= 2 ? palette.gold : palette.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (var index = 0; index < 4; index++) ...<Widget>[
              if (index > 0) const SizedBox(width: 2),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: index < bars ? ink : palette.surfaceHighest,
                  borderRadius: BorderRadius.circular(1),
                ),
                child: SizedBox(width: 4, height: _barHeights[index]),
              ),
            ],
          ],
        ),
        if (dbm != null) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            context.l10n.signalDbm(dbm!),
            style: _label(palette.onSurfaceVariant).copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}

class StrapActionButton extends StatelessWidget {
  const StrapActionButton({
    required this.label,
    required this.onPressed,
    this.prominent = false,
    this.busy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool prominent;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final enabled = onPressed != null && !busy;
    final background = prominent ? palette.amber : palette.surfaceHigh;
    final foreground = prominent ? palette.onAmber : palette.onSurface;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: prominent
                ? <BoxShadow>[
                    BoxShadow(
                      color: palette.amber.withValues(alpha: 0.22),
                      blurRadius: 16,
                    ),
                  ]
                : null,
          ),
          child: SizedBox(
            width: prominent ? double.infinity : null,
            height: prominent ? 56 : 40,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: prominent ? 16 : 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: prominent ? MainAxisSize.max : MainAxisSize.min,
                children: <Widget>[
                  if (!busy && prominent) ...<Widget>[
                    Icon(Icons.bluetooth, size: 20, color: foreground),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: prominent
                          ? _headline(foreground)
                          : _compact(foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SensorGlyph extends StatelessWidget {
  const _SensorGlyph({
    required this.icon,
    required this.color,
    this.large = false,
  });

  final IconData icon;
  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox(
        width: large ? 48 : 44,
        height: large ? 48 : 44,
        child: Icon(icon, color: color, size: large ? 26 : 22),
      ),
    );
  }
}

const List<double> _barHeights = <double>[6, 10, 12, 16];

int signalBars(int? dbm) {
  if (dbm == null) {
    return 0;
  }
  if (dbm >= -60) {
    return 4;
  }
  if (dbm >= -70) {
    return 3;
  }
  if (dbm >= -80) {
    return 2;
  }
  return 1;
}

BoxDecoration _cardDecoration(AppPalette palette) {
  return BoxDecoration(
    color: palette.surfaceLow,
    borderRadius: BorderRadius.circular(8),
    boxShadow: const <BoxShadow>[
      BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 1)),
    ],
  );
}

TextStyle _headline(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.36,
    fontVariations: const <FontVariation>[FontVariation('wght', 600)],
    color: color,
  );
}

TextStyle _compact(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.72,
    fontVariations: const <FontVariation>[FontVariation('wght', 600)],
    color: color,
  );
}

TextStyle _label(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    fontVariations: const <FontVariation>[FontVariation('wght', 700)],
    color: color,
  );
}

TextStyle _body(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 13,
    height: 18 / 13,
    color: color,
  );
}

TextStyle _id(Color color) {
  return TextStyle(
    fontFamily: 'monospace',
    fontSize: 13,
    height: 18 / 13,
    color: color,
  );
}
