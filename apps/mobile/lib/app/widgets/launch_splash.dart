import 'dart:ui' show FlutterView;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Boot splash on black. On Android 12+, the system draws [splash_logo_size] assets
/// at ~2× that dp on screen — [androidLogoSide] matches that apparent size in Flutter.
class LaunchSplash extends StatelessWidget {
  const LaunchSplash({super.key});

  /// [splash_logo_size] (288dp) ×2, plus a few dp — system splash viewport is slightly larger.
  static const double androidLogoSide = 640;

  /// Logical size of the Flutter view: physical pixels ÷ [devicePixelRatio] (= dp on Android).
  static Size _logicalViewSize(FlutterView view) {
    final double dpr = view.devicePixelRatio;
    return Size(view.physicalSize.width / dpr, view.physicalSize.height / dpr);
  }

  @override
  Widget build(BuildContext context) {
    final bool android = defaultTargetPlatform == TargetPlatform.android;
    final FlutterView view = View.of(context);
    final Size screen = _logicalViewSize(view);
    final double side =
        android ? androidLogoSide : screen.width * 0.52;
    final String asset = android
        ? 'brand/splash-android-icon.png'
        : 'brand/splash-logo.png';

    final Widget logo = Image(
      image: AssetImage(asset),
      fit: BoxFit.contain,
      gaplessPlayback: true,
      semanticLabel: 'Petrik Fitness',
    );

    Widget logoSlot = SizedBox.square(
      dimension: side,
      child: android ? ClipOval(child: logo) : logo,
    );

    // Center clamps max width to the screen; system splash does not. Force [androidLogoSide]² dp.
    if (android) {
      logoSlot = OverflowBox(
        minWidth: side,
        maxWidth: side,
        minHeight: side,
        maxHeight: side,
        child: logoSlot,
      );
    }

    return ClipRect(
      child: SizedBox(
        width: screen.width,
        height: screen.height,
        child: ColoredBox(
          color: const Color(0xFF000000),
          child: Center(child: logoSlot),
        ),
      ),
    );
  }
}