import 'package:flutter/services.dart';

/// Portrait for every screen. The full-screen heart-rate chart is the only
/// place that may turn the phone sideways.
abstract final class AppOrientation {
  static const List<DeviceOrientation> _portrait = <DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ];

  static const List<DeviceOrientation> _landscape = <DeviceOrientation>[
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  /// Open full-screen charts. Above zero, the phone may stay landscape.
  static int _charts = 0;

  static bool get chartIsOpen => _charts > 0;

  /// Lock the app upright. Call this before the first frame.
  static Future<void> lockPortrait() {
    _charts = 0;
    return SystemChrome.setPreferredOrientations(_portrait);
  }

  /// A full-screen chart is on screen. Turn sideways until [leaveChart].
  static Future<void> enterChart() {
    _charts++;
    return SystemChrome.setPreferredOrientations(_landscape);
  }

  /// Chart closed. Portrait returns once the last chart is gone.
  static Future<void> leaveChart() {
    if (_charts > 0) {
      _charts--;
    }
    return _apply();
  }

  /// Put the current rule back after the app returns to the foreground.
  static Future<void> reapply() => _apply();

  static Future<void> _apply() {
    return SystemChrome.setPreferredOrientations(
      _charts > 0 ? _landscape : _portrait,
    );
  }
}
