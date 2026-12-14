import 'dart:async';

import 'package:fitness_challenge/features/premium/data/program_screen_capture_guard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Enables capture protection for the owned program tab.
class ProgramScreenCaptureScope extends StatefulWidget {
  const ProgramScreenCaptureScope({required this.child, super.key});

  final Widget child;

  @override
  State<ProgramScreenCaptureScope> createState() =>
      _ProgramScreenCaptureScopeState();
}

class _ProgramScreenCaptureScopeState extends State<ProgramScreenCaptureScope>
    with WidgetsBindingObserver {
  static bool get _isIos =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  StreamSubscription<ProgramCaptureEvent>? _captureSub;
  VoidCallback? _routerListener;
  GoRouter? _router;

  var _wantsGuard = false;
  var _nativeGuardOn = false;
  var _recordingCaptured = false;
  var _screenshotMasked = false;

  bool get _showBlackMask =>
      _nativeGuardOn && (_recordingCaptured || _screenshotMasked);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _teardownRouterListen();
    unawaited(_setNativeGuard(false));
    unawaited(_captureSub?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_applyNativeGuard());
      return;
    }
    if (state != AppLifecycleState.resumed && _nativeGuardOn) {
      unawaited(_setNativeGuard(false));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final GoRouter router = GoRouter.of(context);
    if (!identical(_router, router)) {
      _teardownRouterListen();
      _router = router;
      _routerListener = _reevaluate;
      router.routerDelegate.addListener(_routerListener!);
    }
    _reevaluate();
  }

  void _teardownRouterListen() {
    if (_router != null && _routerListener != null) {
      _router!.routerDelegate.removeListener(_routerListener!);
    }
    _routerListener = null;
    _router = null;
  }

  void _reevaluate() {
    if (!mounted) {
      return;
    }
    final bool tabVisible = TickerMode.of(context);
    final String path = GoRouter.of(context).state.uri.path;
    final bool onProgramShell = path == '/standards';
    final bool wants = tabVisible && onProgramShell;
    if (wants == _wantsGuard) {
      return;
    }
    _wantsGuard = wants;
    unawaited(_applyNativeGuard());
  }

  Future<void> _applyNativeGuard() async {
    if (!mounted) {
      return;
    }
    final bool resumed =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    final bool enable = _wantsGuard && resumed;
    await _setNativeGuard(enable);
  }

  Future<void> _setNativeGuard(bool enable) async {
    if (enable == _nativeGuardOn) {
      return;
    }
    _nativeGuardOn = enable;
    if (!enable) {
      _recordingCaptured = false;
      _screenshotMasked = false;
      await _captureSub?.cancel();
      _captureSub = null;
    } else if (_isIos && _captureSub == null) {
      _captureSub = ProgramScreenCaptureGuard.instance
          .events()
          .listen(_onCaptureEvent);
    }
    await ProgramScreenCaptureGuard.instance.setEnabled(enable);
    if (mounted) {
      setState(() {});
    }
  }

  void _onCaptureEvent(ProgramCaptureEvent event) {
    if (!mounted || !_nativeGuardOn) {
      return;
    }
    setState(() {
      _recordingCaptured = event.screenCaptured;
      if (event.screenshotTaken) {
        _screenshotMasked = true;
      }
    });
  }

  void _dismissScreenshotMask() {
    if (!_screenshotMasked || _recordingCaptured) {
      return;
    }
    setState(() {
      _screenshotMasked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool tabVisible = TickerMode.of(context);
    final bool onProgramShell =
        GoRouter.of(context).state.uri.path == '/standards';
    final bool wantsGuard = tabVisible && onProgramShell;
    if (wantsGuard != _wantsGuard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _reevaluate();
        }
      });
    }

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        if (_showBlackMask)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _dismissScreenshotMask,
              child: const ColoredBox(
                color: Colors.black,
                child: SizedBox.expand(),
              ),
            ),
          ),
      ],
    );
  }
}