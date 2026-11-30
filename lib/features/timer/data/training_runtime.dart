import 'package:flutter/services.dart';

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
  String? _body;
  DateTime? _shownAt;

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
    final now = DateTime.now();
    final phaseChanged = title != _title;
    final recent =
        _shownAt != null &&
        now.difference(_shownAt!) < const Duration(seconds: 5);
    // The on-screen clock is the wall clock. Pushing the notification on
    // every second stalls that clock.
    if (_active && recent && !phaseChanged) {
      return;
    }
    _title = title;
    _body = body;
    _shownAt = now;
    final method = _active ? 'update' : 'start';
    _active = true;
    try {
      await _channel.invokeMethod<void>(method, <String, String>{
        'title': title,
        'body': body,
        'time': time,
      });
    } on MissingPluginException {
      _active = false;
    } on PlatformException {
      // The phone can refuse the notification. The timer still runs in front.
    }
  }

  Future<void> stop() async {
    if (!_active) {
      return;
    }
    _active = false;
    _title = null;
    _body = null;
    _shownAt = null;
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      // Tests and platforms without the channel have nothing to stop.
    } on PlatformException {
      // The service is already gone.
    }
  }
}
