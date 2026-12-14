import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Native screenshot / screen-capture hooks for the owned training-plan tab.
final class ProgramScreenCaptureGuard {
  ProgramScreenCaptureGuard._();

  static final ProgramScreenCaptureGuard instance = ProgramScreenCaptureGuard._();

  static const MethodChannel _methodChannel = MethodChannel(
    'com.petrixon.fch/program_screen_capture',
  );
  static const EventChannel _eventChannel = EventChannel(
    'com.petrixon.fch/program_screen_capture/events',
  );

  Stream<ProgramCaptureEvent>? _events;

  /// iOS emits capture/recording changes; Android never streams (FLAG_SECURE only).
  Stream<ProgramCaptureEvent> events() {
    return _events ??= _eventChannel
        .receiveBroadcastStream()
        .map((Object? raw) => ProgramCaptureEvent.fromMap(raw))
        .handleError((Object _, StackTrace _) {});
  }

  Future<void> setEnabled(bool enabled) async {
    if (kIsWeb) {
      return;
    }
    try {
      await _methodChannel.invokeMethod<void>('setEnabled', enabled);
    } on MissingPluginException {
      // Desktop / tests.
    } on PlatformException catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'program_screen_capture_guard',
          context: ErrorDescription('setEnabled($enabled)'),
        ),
      );
    }
  }
}

final class ProgramCaptureEvent {
  const ProgramCaptureEvent({
    required this.screenCaptured,
    this.screenshotTaken = false,
  });

  factory ProgramCaptureEvent.fromMap(Object? raw) {
    if (raw is! Map) {
      return const ProgramCaptureEvent(screenCaptured: false);
    }
    final map = Map<Object?, Object?>.from(raw);
    return ProgramCaptureEvent(
      screenCaptured: map['screenCaptured'] == true,
      screenshotTaken: map['screenshotTaken'] == true,
    );
  }

  /// Screen recording, mirroring, or other system capture (UIScreen.isCaptured).
  final bool screenCaptured;

  /// iOS screenshot taken while the guard is active (post-capture notification only).
  final bool screenshotTaken;
}