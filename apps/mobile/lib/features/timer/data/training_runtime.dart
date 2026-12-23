import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keeps a running training alive when the phone is locked.
///
/// Android shows an ongoing notification from a foreground service.
/// iOS starts a workout session and a Live Activity.
final class TrainingRuntime {
  TrainingRuntime._();

  static final TrainingRuntime instance = TrainingRuntime._();

  static const _channel = MethodChannel('com.petrixon.fch/training_runtime');

  void Function()? onPause;
  void Function()? onStop;

  var _listening = false;
  var _active = false;
  String? _title;
  String? _publishedTitle;
  String? _publishedTime;
  String? _pendingTitle;
  String? _pendingBody;
  String? _pendingTime;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;
  var _keepScreenOnRequested = false;
  var _keepScreenOnApplied = false;
  Future<void> _keepScreenChain = Future<void>.value();
  var _platformBusy = false;
  String? _queuedTitle;
  String? _queuedBody;
  String? _queuedTime;

  void setLifecycle(AppLifecycleState state) {
    final bool wasForeground = _lifecycle == AppLifecycleState.resumed;
    final bool isForeground = state == AppLifecycleState.resumed;
    _lifecycle = state;
    if (wasForeground != isForeground) {
      unawaited(_enqueueKeepScreenApply());
    }
    if (wasForeground &&
        state != AppLifecycleState.resumed &&
        _active &&
        _pendingTitle != null &&
        _pendingBody != null &&
        _pendingTime != null) {
      _queuedTitle = _pendingTitle;
      _queuedBody = _pendingBody;
      _queuedTime = _pendingTime;
      if (!_platformBusy) {
        unawaited(_drainPlatformQueue());
      }
    }
  }

  bool get _appForeground => _lifecycle == AppLifecycleState.resumed;

  /// Stops the phone from dimming or locking while a timer is running in-app.
  ///
  /// When the session is paused, or the app is not in the foreground, the flag
  /// is cleared so the battery is not drained needlessly.
  Future<void> syncKeepScreenOn({required bool running}) async {
    _keepScreenOnRequested = running;
    await _enqueueKeepScreenApply();
  }

  /// Applies keep-screen changes one after another so a late enable cannot
  /// land after the training has already finished.
  Future<void> _enqueueKeepScreenApply() {
    final Future<void> next = _keepScreenChain.then(
      (_) => _applyKeepScreenOn(),
    );
    _keepScreenChain = next.catchError((Object _) {});
    return next;
  }

  Future<void> _applyKeepScreenOn() async {
    final bool shouldApply = _keepScreenOnRequested && _appForeground;
    if (shouldApply) {
      if (_keepScreenOnApplied) {
        return;
      }
      try {
        await _channel.invokeMethod<void>('setKeepScreenOn', <String, bool>{
          'enabled': true,
        });
        _keepScreenOnApplied = true;
      } on MissingPluginException {
        _keepScreenOnApplied = false;
      } on PlatformException {
        // The window may be gone during teardown.
      }
      return;
    }
    // Always hit the platform when releasing. If a prior disable failed we can
    // otherwise think the screen is off while FLAG_KEEP_SCREEN_ON stays set.
    _keepScreenOnApplied = false;
    try {
      await _channel.invokeMethod<void>('setKeepScreenOn', <String, bool>{
        'enabled': false,
      });
    } on MissingPluginException {
      // Tests and platforms without the channel have nothing to clear.
    } on PlatformException {
      // The window may be gone during teardown.
    }
  }

  void bind() {
    if (_listening) {
      return;
    }
    _listening = true;
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method != 'action') {
        return;
      }
      switch (call.arguments) {
        case 'pause':
          onPause?.call();
        case 'stop':
          onStop?.call();
      }
    });
  }

  Future<void> show({
    required String title,
    required String body,
    required String time,
  }) async {
    final phaseChanged = title != _title;
    _title = title;
    _pendingTitle = title;
    _pendingBody = body;
    _pendingTime = time;
    if (_active &&
        !phaseChanged &&
        title == _publishedTitle &&
        time == _publishedTime) {
      return;
    }
    // While the app is open the on-screen clock is enough. The notification
    // only needs the countdown when the phone is locked or the app is away.
    if (_active &&
        !phaseChanged &&
        _appForeground &&
        title == _publishedTitle) {
      return;
    }
    _queuedTitle = title;
    _queuedBody = body;
    _queuedTime = time;
    if (_platformBusy) {
      return;
    }
    unawaited(_drainPlatformQueue());
  }

  Future<void> _drainPlatformQueue() async {
    _platformBusy = true;
    try {
      while (_queuedTitle != null &&
          _queuedBody != null &&
          _queuedTime != null) {
        final String title = _queuedTitle!;
        final String body = _queuedBody!;
        final String time = _queuedTime!;
        _queuedTitle = null;
        _queuedBody = null;
        _queuedTime = null;
        _publishedTitle = title;
        _publishedTime = time;
        final String method = _active ? 'update' : 'start';
        _active = true;
        try {
          await _channel.invokeMethod<void>(method, <String, String>{
            'title': title,
            'body': body,
            'time': time,
          });
        } on MissingPluginException {
          _active = false;
          return;
        } on PlatformException {
          // The phone can refuse the notification. The timer still runs in front.
        }
      }
    } finally {
      _platformBusy = false;
      if (_queuedTitle != null) {
        unawaited(_drainPlatformQueue());
      }
    }
  }

  Future<void> stop() async {
    await syncKeepScreenOn(running: false);
    if (!_active) {
      return;
    }
    _active = false;
    _title = null;
    _publishedTitle = null;
    _publishedTime = null;
    _pendingTitle = null;
    _pendingBody = null;
    _pendingTime = null;
    _queuedTitle = null;
    _queuedBody = null;
    _queuedTime = null;
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      // Tests and platforms without the channel have nothing to stop.
    } on PlatformException {
      // The service is already gone.
    }
  }
}
