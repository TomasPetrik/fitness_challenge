import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/heart_rate_failure_text.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_device_tile.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_ble/universal_ble.dart';

class DeviceScanPage extends ConsumerStatefulWidget {
  const DeviceScanPage({super.key});

  @override
  ConsumerState<DeviceScanPage> createState() => _DeviceScanPageState();
}

class _DeviceScanPageState extends ConsumerState<DeviceScanPage> {
  NavigatorState? _navigator;
  Route<void>? _promptRoute;
  var _promptDismissed = false;
  var _scanOnOpenDone = false;

  @override
  void initState() {
    super.initState();
    _scheduleBluetoothPrompt();
    _scheduleOpenScan();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navigator = Navigator.of(context, rootNavigator: true);
  }

  @override
  void dispose() {
    final route = _promptRoute;
    final navigator = _navigator;
    _promptRoute = null;
    if (route != null && route.isActive && navigator != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) {
          navigator.removeRoute(route);
        }
      });
    }
    super.dispose();
  }

  void _scheduleBluetoothPrompt() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (ref.read(heartRateMonitorProvider) is HeartRateMonitorBluetoothOff) {
        _openBluetoothPrompt();
        return;
      }
      _promptDismissed = false;
      _closeBluetoothPrompt();
    });
  }

  void _openBluetoothPrompt() {
    if (_promptDismissed || _promptRoute != null || !mounted) {
      return;
    }
    final navigator = _navigator;
    if (navigator == null) {
      return;
    }
    final route = DialogRoute<void>(
      context: context,
      builder: (BuildContext context) => const _BluetoothRequiredDialog(),
    );
    _promptRoute = route;
    unawaited(
      navigator.push(route).whenComplete(() {
        if (!identical(_promptRoute, route)) {
          return;
        }
        _promptRoute = null;
        _promptDismissed = true;
      }),
    );
  }

  void _closeBluetoothPrompt() {
    final route = _promptRoute;
    final navigator = _navigator;
    if (route == null || navigator == null || !route.isActive) {
      return;
    }
    _promptRoute = null;
    navigator.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(heartRateMonitorProvider);
    ref.listen<HeartRateMonitorState>(heartRateMonitorProvider, (
      HeartRateMonitorState? previous,
      HeartRateMonitorState next,
    ) {
      final wasOff = previous is HeartRateMonitorBluetoothOff;
      final isOff = next is HeartRateMonitorBluetoothOff;
      if (wasOff != isOff) {
        _scheduleBluetoothPrompt();
      }
      _scheduleOpenScan();
    });
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    final appBar = GlassAppBar.page(
      darkTitle: l10n.appBarBleScan,
      showProfile: false,
      actions: <Widget>[
        IconButton(
          tooltip: l10n.strapInstructionsTitle,
          onPressed: _openInstructions,
          icon: const Icon(Icons.info_outline),
        ),
      ],
    );
    if (state is HeartRateMonitorBluetoothOff) {
      return Scaffold(
        backgroundColor: palette.shell,
        extendBodyBehindAppBar: true,
        appBar: appBar,
        body: const _BluetoothOffMessage(),
      );
    }
    final remembered = switch (ref.watch(lastStrapIdProvider)) {
      AsyncData<String?>(:final value) => value,
      _ => null,
    };
    final autoConnect = ref.watch(strapAutoConnectProvider);
    final board = _board(state, remembered);
    final scanning =
        state is HeartRateMonitorScanning ||
        state is HeartRateMonitorReconnecting;
    final others = board.others;
    final showEmpty =
        others.isEmpty &&
        board.featured == null &&
        (state is HeartRateMonitorReady || state is HeartRateMonitorFailure);
    return Scaffold(
      backgroundColor: palette.shell,
      extendBodyBehindAppBar: true,
      appBar: appBar,
      body: RefreshIndicator(
        edgeOffset: glassTopInset(context),
        color: palette.amber,
        backgroundColor: palette.surfaceHigh,
        onRefresh: _rescan,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            top: glassTopInset(context),
            bottom: 24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: <Widget>[
            _ModuleBar(
              label: _moduleLabel(l10n, state),
              scanning: scanning,
              onRescan: () => unawaited(_rescan()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _RadarCard(
                    scanning: scanning,
                    title: l10n.scanRadarTitle,
                    body: _radarBody(l10n, state),
                    protocol: l10n.scanProtocol,
                    live: l10n.scanLive,
                  ),
                  if (board.featured != null) ...<Widget>[
                    const SizedBox(height: 24),
                    _SectionLabel(
                      title: l10n.lastStrapSection,
                      trailing: autoConnect ? l10n.autoSync : null,
                    ),
                    const SizedBox(height: 4),
                    SavedStrapCard(
                      device: board.featured!,
                      inRange: board.featuredInRange,
                      connecting: switch (state) {
                        HeartRateMonitorConnecting(:final device) =>
                          device.id == board.featured!.id,
                        HeartRateMonitorReconnecting(:final device) =>
                          device.id == board.featured!.id,
                        _ => false,
                      },
                      connected: state is HeartRateMonitorLive,
                      onOpen: () => _openDevice(board.featured!),
                      onConnect: () => unawaited(
                        ref
                            .read(heartRateMonitorProvider.notifier)
                            .connect(board.featured!.id),
                      ),
                    ),
                  ],
                  if (others.isNotEmpty || showEmpty) ...<Widget>[
                    const SizedBox(height: 24),
                    _SectionLabel(
                      title: l10n.foundStraps(others.length),
                      trailing: scanning ? l10n.liveSignal : null,
                      live: scanning,
                    ),
                    const SizedBox(height: 4),
                    if (showEmpty)
                      _NoteCard(text: l10n.noStrapsFound)
                    else
                      for (
                        var index = 0;
                        index < others.length;
                        index++
                      ) ...<Widget>[
                        if (index > 0) const SizedBox(height: 10),
                        HeartRateDeviceTile(
                          key: ValueKey<String>(others[index].id),
                          device: others[index],
                          isConnecting:
                              state is HeartRateMonitorConnecting &&
                              state.device.id == others[index].id,
                          onConnect: state is HeartRateMonitorConnecting
                              ? null
                              : () => unawaited(
                                  ref
                                      .read(heartRateMonitorProvider.notifier)
                                      .connect(others[index].id),
                                ),
                        ),
                      ],
                  ],
                  const SizedBox(height: 24),
                  _AutoConnectCard(
                    enabled: autoConnect,
                    onChanged: (bool enabled) {
                      ref
                          .read(heartRateMonitorProvider.notifier)
                          .setAutoConnect(enabled);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _scheduleOpenScan() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _scanOnOpen();
    });
  }

  /// Starts a search as soon as this screen is open and Bluetooth is on.
  void _scanOnOpen() {
    final state = ref.read(heartRateMonitorProvider);
    if (state is HeartRateMonitorChecking ||
        state is HeartRateMonitorBluetoothOff ||
        state is HeartRateMonitorPermissionDenied) {
      _scanOnOpenDone = false;
      return;
    }
    if (_scanOnOpenDone) {
      return;
    }
    _scanOnOpenDone = true;
    if (state is HeartRateMonitorScanning ||
        state is HeartRateMonitorConnecting ||
        state is HeartRateMonitorReconnecting ||
        state is HeartRateMonitorLive) {
      return;
    }
    unawaited(ref.read(heartRateMonitorProvider.notifier).startScan());
  }

  Future<void> _rescan() async {
    if (ref.read(heartRateMonitorProvider) is HeartRateMonitorBluetoothOff) {
      _promptDismissed = false;
      _openBluetoothPrompt();
      return;
    }
    await ref.read(heartRateMonitorProvider.notifier).restartScan();
  }

  void _openInstructions() {
    final palette = AppPalette.of(context);
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: palette.surfaceLow,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
        builder: (BuildContext sheetContext) {
          final bottom = MediaQuery.viewPaddingOf(sheetContext).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottom),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _SheetHandle(),
                SizedBox(height: 16),
                _InstructionsCard(),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDevice(HeartRateDevice device) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final name = device.name.isEmpty ? l10n.savedStrapName : device.name;
    unawaited(
      showModalBottomSheet<void>(
        context: context,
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
                            .removePairing(device.id),
                      );
                    },
                  ),
                  ListTile(
                    title: Text(sheetContext.l10n.cancel),
                    onTap: () => Navigator.of(sheetContext).pop(),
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

class _Board {
  const _Board({
    required this.featured,
    required this.featuredInRange,
    required this.others,
  });

  final HeartRateDevice? featured;
  final bool featuredInRange;
  final List<HeartRateDevice> others;
}

_Board _board(HeartRateMonitorState state, String? rememberedId) {
  final discovered = <HeartRateDevice>[...state.devices]
    ..sort(
      (HeartRateDevice a, HeartRateDevice b) =>
          (b.signalStrength ?? -200).compareTo(a.signalStrength ?? -200),
    );
  if (state is HeartRateMonitorLive) {
    return _Board(
      featured: state.device,
      featuredInRange: true,
      others: const <HeartRateDevice>[],
    );
  }
  final HeartRateDevice? pending = switch (state) {
    HeartRateMonitorConnecting(:final device) => device,
    HeartRateMonitorReconnecting(:final device) => device,
    _ => null,
  };
  if (pending != null) {
    final device = pending;
    return _Board(
      featured: device,
      featuredInRange: true,
      others: <HeartRateDevice>[
        for (final item in discovered)
          if (item.id != device.id) item,
      ],
    );
  }
  HeartRateDevice? featured;
  var inRange = false;
  if (rememberedId != null) {
    final known = discovered.where((HeartRateDevice item) {
      return item.id == rememberedId;
    });
    if (known.isNotEmpty) {
      featured = known.first;
      inRange = true;
    } else {
      featured = HeartRateDevice(
        id: rememberedId,
        name: '',
        connectionStatus: HeartRateConnectionStatus.disconnected,
      );
    }
  }
  final featuredId = featured?.id;
  return _Board(
    featured: featured,
    featuredInRange: inRange,
    others: <HeartRateDevice>[
      for (final item in discovered)
        if (item.id != featuredId) item,
    ],
  );
}

String _moduleLabel(AppLocalizations l10n, HeartRateMonitorState state) {
  return switch (state) {
    HeartRateMonitorChecking() => l10n.checkingBluetooth,
    HeartRateMonitorBluetoothOff() => l10n.bluetoothOff,
    HeartRateMonitorPermissionDenied() => l10n.bluetoothPermissionRequired,
    _ => l10n.bleModuleActive,
  };
}

String _radarBody(AppLocalizations l10n, HeartRateMonitorState state) {
  return switch (state) {
    HeartRateMonitorChecking() => l10n.checkingBluetooth,
    HeartRateMonitorBluetoothOff() => l10n.bluetoothOffLong,
    HeartRateMonitorPermissionDenied() => l10n.bluetoothPermissionBody,
    HeartRateMonitorScanning() => l10n.scanRadarBody,
    HeartRateMonitorConnecting() => l10n.connecting,
    HeartRateMonitorReconnecting() => l10n.connecting,
    HeartRateMonitorLive() => l10n.strapConnected,
    HeartRateMonitorFailure(:final failure) => heartRateFailureText(
      l10n,
      failure,
    ),
    HeartRateMonitorReady() => l10n.readyToScan,
  };
}

class _ModuleBar extends StatelessWidget {
  const _ModuleBar({
    required this.label,
    required this.scanning,
    required this.onRescan,
  });

  final String label;
  final bool scanning;
  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ink = scanning ? palette.gold : palette.onSurfaceVariant;
    return ColoredBox(
      color: palette.surfaceLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: <Widget>[
            _PulseDot(active: scanning, color: ink),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _label(ink),
              ),
            ),
            const SizedBox(width: 8),
            _RescanButton(scanning: scanning, onPressed: onRescan),
          ],
        ),
      ),
    );
  }
}

class _RescanButton extends StatefulWidget {
  const _RescanButton({required this.scanning, required this.onPressed});

  final bool scanning;
  final VoidCallback onPressed;

  @override
  State<_RescanButton> createState() => _RescanButtonState();
}

class _RescanButtonState extends State<_RescanButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(_RescanButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  void _follow() {
    final motion = widget.scanning && !MediaQuery.disableAnimationsOf(context);
    if (motion) {
      if (!_spin.isAnimating) {
        unawaited(_spin.repeat());
      }
      return;
    }
    _spin
      ..stop()
      ..value = 0;
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceHigh,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: widget.onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              RotationTransition(
                turns: _spin,
                child: Icon(Icons.sync, size: 22, color: palette.gold),
              ),
              const SizedBox(width: 8),
              Text(
                context.l10n.rescan.toUpperCase(),
                style: TextStyle(
                  fontFamily: AppFonts.body,
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  fontVariations: const <FontVariation>[
                    FontVariation('wght', 700),
                  ],
                  color: palette.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadarCard extends StatelessWidget {
  const _RadarCard({
    required this.scanning,
    required this.title,
    required this.body,
    required this.protocol,
    required this.live,
  });

  final bool scanning;
  final String title;
  final String body;
  final String protocol;
  final String live;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: palette.canvas,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  _ScanRadar(active: scanning),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title.toUpperCase(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _headline(palette.onSurface),
                        ),
                        const SizedBox(height: 2),
                        Text(body, style: _body(palette.onSurfaceVariant)),
                        const SizedBox(height: 4),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: <Widget>[
                            if (scanning)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: palette.gold,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const SizedBox(width: 6, height: 6),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    live.toUpperCase(),
                                    style: _label(palette.gold),
                                  ),
                                ],
                              ),
                            Text(
                              protocol.toUpperCase(),
                              style: _label(palette.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (scanning)
              LinearProgressIndicator(
                minHeight: 6,
                color: palette.amber,
                backgroundColor: palette.surfaceHigh,
              ),
          ],
        ),
      ),
    );
  }
}

class _ScanRadar extends StatefulWidget {
  const _ScanRadar({required this.active});

  final bool active;

  @override
  State<_ScanRadar> createState() => _ScanRadarState();
}

class _ScanRadarState extends State<_ScanRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(_ScanRadar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  void _follow() {
    final motion = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (motion) {
      if (!_pulse.isAnimating) {
        unawaited(_pulse.repeat());
      }
      return;
    }
    _pulse
      ..stop()
      ..value = 0;
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      width: 64,
      height: 64,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (BuildContext context, Widget? child) {
          final t = Curves.easeOut.transform(_pulse.value);
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.surface,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.expand(),
              ),
              if (widget.active)
                Opacity(
                  opacity: (1 - t) * 0.55,
                  child: Transform.scale(
                    scale: 0.55 + (t * 0.75),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.gold.withValues(alpha: 0.28),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              child!,
            ],
          );
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surfaceHigh,
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: palette.amber.withValues(alpha: 0.3),
                blurRadius: 12,
              ),
            ],
          ),
          child: Icon(Icons.sensors, color: palette.gold, size: 20),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.title,
    required this.trailing,
    this.live = false,
  });

  final String title;
  final String? trailing;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: _label(palette.onSurfaceVariant),
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 8),
          if (live) ...<Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.gold,
                shape: BoxShape.circle,
              ),
              child: const SizedBox(width: 6, height: 6),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            trailing!.toUpperCase(),
            style: _label(live ? palette.onSurfaceVariant : palette.gold),
          ),
        ],
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, style: _body(palette.onSurfaceVariant)),
      ),
    );
  }
}

class _AutoConnectCard extends StatelessWidget {
  const _AutoConnectCard({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.autoConnectTitle.toUpperCase(),
                    style: _headline(palette.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.autoConnectBody,
                    style: _body(palette.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch(
              value: enabled,
              thumbColor: WidgetStateProperty.resolveWith((
                Set<WidgetState> states,
              ) {
                if (states.contains(WidgetState.selected)) {
                  return palette.onAmber;
                }
                return palette.onSurface;
              }),
              trackColor: WidgetStateProperty.resolveWith((
                Set<WidgetState> states,
              ) {
                if (states.contains(WidgetState.selected)) {
                  return palette.amber;
                }
                return palette.surfaceHighest;
              }),
              trackOutlineColor: const WidgetStatePropertyAll<Color>(
                Color(0x00000000),
              ),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).onSurfaceVariant.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(2),
      ),
      child: const SizedBox(width: 32, height: 4),
    );
  }
}

class _InstructionsCard extends StatelessWidget {
  const _InstructionsCard();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(Icons.bluetooth, color: palette.gold, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.strapInstructionsTitle.toUpperCase(),
                style: _compact(
                  palette.onSurface,
                ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.7),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.strapInstructionsBody,
                style: _body(palette.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.strapInstructionsSupport,
                style: _body(palette.outline),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(_PulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  void _follow() {
    final motion = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (motion) {
      if (!_pulse.isAnimating) {
        unawaited(_pulse.repeat(reverse: true));
      }
      return;
    }
    _pulse
      ..stop()
      ..value = 1;
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_pulse),
      child: DecoratedBox(
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
        child: const SizedBox(width: 8, height: 8),
      ),
    );
  }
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

class _BluetoothOffMessage extends StatelessWidget {
  const _BluetoothOffMessage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.bluetooth_disabled, color: palette.gold, size: 40),
            const SizedBox(height: 16),
            Text(
              l10n.bluetoothRequiredTitle,
              textAlign: TextAlign.center,
              style: _headline(palette.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.bluetoothRequiredBody,
              textAlign: TextAlign.center,
              style: _body(palette.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for Bluetooth, and lets the user leave the screen.
class _BluetoothRequiredDialog extends StatelessWidget {
  const _BluetoothRequiredDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final canRequest = switch (Theme.of(context).platform) {
      TargetPlatform.android ||
      TargetPlatform.linux ||
      TargetPlatform.windows => true,
      TargetPlatform.iOS ||
      TargetPlatform.macOS ||
      TargetPlatform.fuchsia => false,
    };
    return AlertDialog(
      icon: Icon(Icons.bluetooth_disabled, color: palette.gold, size: 40),
      title: Text(l10n.bluetoothRequiredTitle, textAlign: TextAlign.center),
      content: Text(l10n.bluetoothRequiredBody, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actionsOverflowAlignment: OverflowBarAlignment.center,
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.chartClose),
        ),
        if (canRequest)
          FilledButton(
            onPressed: () => unawaited(_requestBluetooth()),
            child: Text(l10n.turnOnBluetooth),
          ),
      ],
    );
  }
}

Future<void> _requestBluetooth() async {
  try {
    await UniversalBle.enableBluetooth();
  } on Object {
    // The prompt stays until the adapter reports that Bluetooth is on.
  }
}
