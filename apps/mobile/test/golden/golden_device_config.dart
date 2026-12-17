import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// One portrait viewport used by the screenshot export.
///
/// [logicalWidth] and [logicalHeight] are Flutter layout points.
/// [physicalWidth] and [physicalHeight] are panel pixels.
/// [devicePixelRatio] is physical ÷ logical.
class GoldenDeviceConfig {
  const GoldenDeviceConfig({
    required this.id,
    required this.folderName,
    required this.displayName,
    required this.platform,
    required this.logicalWidth,
    required this.logicalHeight,
    required this.physicalWidth,
    required this.physicalHeight,
    required this.devicePixelRatio,
    required this.safeTop,
    required this.safeBottom,
    required this.keyboardInset,
    required this.specNote,
  });

  final String id;
  final String folderName;
  final String displayName;
  final TargetPlatform platform;

  /// Flutter viewport, in logical pixels.
  final double logicalWidth;
  final double logicalHeight;

  /// Panel resolution, in physical pixels.
  final double physicalWidth;
  final double physicalHeight;
  final double devicePixelRatio;

  /// Status bar / Dynamic Island inset, in logical pixels.
  final double safeTop;

  /// Home indicator or navigation bar inset, in logical pixels.
  final double safeBottom;

  /// Software keyboard height for form shots, in logical pixels.
  final double keyboardInset;

  /// Where the numbers come from. Safe-area insets are called out when a
  /// vendor does not publish them.
  final String specNote;

  Size get logicalSize => Size(logicalWidth, logicalHeight);

  Size get physicalSize => Size(physicalWidth, physicalHeight);

  int get exportWidth => (logicalWidth * devicePixelRatio).round();

  int get exportHeight => (logicalHeight * devicePixelRatio).round();

  static const List<GoldenDeviceConfig> all = <GoldenDeviceConfig>[
    samsungA14,
    iphone14Pro,
    iphone18ProMax,
    lowEnd,
    highEnd,
  ];

  static GoldenDeviceConfig byId(String id) {
    for (final GoldenDeviceConfig device in all) {
      if (device.id == id) {
        return device;
      }
    }
    throw ArgumentError.value(
      id,
      'id',
      'Expected one of: ${all.map((GoldenDeviceConfig d) => d.id).join(', ')}',
    );
  }

  /// Galaxy A14 LTE. Samsung publishes 1080 × 2408 at about 400 ppi.
  ///
  /// 400 / 160 = 2.5, so the Flutter viewport is 432 × 963.2.
  /// The 24 dp status bar and 48 dp navigation bar are typical Android
  /// system insets. Samsung does not publish those insets.
  static const GoldenDeviceConfig samsungA14 = GoldenDeviceConfig(
    id: 'samsung_a14',
    folderName: 'SAMSUNG_A14',
    displayName: 'Samsung Galaxy A14',
    platform: TargetPlatform.android,
    logicalWidth: 432,
    logicalHeight: 963.2,
    physicalWidth: 1080,
    physicalHeight: 2408,
    devicePixelRatio: 2.5,
    safeTop: 24,
    safeBottom: 48,
    keyboardInset: 280,
    specNote:
        'Samsung Galaxy A14: 6.6" 1080×2408, ~400 ppi. '
        'Logical size is 1080/2.5 × 2408/2.5. '
        'Status and navigation insets are typical Android bars, not a Samsung measurement.',
  );

  /// iPhone 14 Pro. 393 × 852 points at 3x is 1179 × 2556 pixels.
  ///
  /// Apple does not publish safe-area insets. 59 / 34 matches the
  /// Dynamic Island simulator insets for this point size.
  static const GoldenDeviceConfig iphone14Pro = GoldenDeviceConfig(
    id: 'iphone_14_pro',
    folderName: 'IPHONE_14_PRO',
    displayName: 'iPhone 14 Pro',
    platform: TargetPlatform.iOS,
    logicalWidth: 393,
    logicalHeight: 852,
    physicalWidth: 1179,
    physicalHeight: 2556,
    devicePixelRatio: 3,
    safeTop: 59,
    safeBottom: 34,
    keyboardInset: 336,
    specNote:
        'iPhone 14 Pro: 393×852 pt, @3x, 1179×2556 px. '
        'Safe area 59/34 is the Dynamic Island simulator inset. Apple does not publish it.',
  );

  /// iPhone 18 Pro Max. Apple lists a 6.9" panel at 2868 × 1320 and 460 ppi
  /// (support.apple.com, iPhone 18 Pro Max tech specs, 2026).
  ///
  /// 1320 / 3 = 440 and 2868 / 3 = 956, the same point size as iPhone 16 Pro Max
  /// and iPhone 17 Pro Max. Apple does not publish safe-area insets.
  /// 62 / 34 is the Dynamic Island inset used for this 440 × 956 point panel.
  static const GoldenDeviceConfig iphone18ProMax = GoldenDeviceConfig(
    id: 'iphone_18_pro_max',
    folderName: 'IPHONE_18_PRO_MAX',
    displayName: 'iPhone 18 Pro Max',
    platform: TargetPlatform.iOS,
    logicalWidth: 440,
    logicalHeight: 956,
    physicalWidth: 1320,
    physicalHeight: 2868,
    devicePixelRatio: 3,
    safeTop: 62,
    safeBottom: 34,
    keyboardInset: 336,
    specNote:
        'iPhone 18 Pro Max: Apple tech specs, 2868×1320 px at 460 ppi. '
        'Logical 440×956 at @3x. Safe area 62/34 is the large Dynamic Island inset, not an Apple-published number.',
  );

  /// Synthetic small phone. Not a specific handset.
  static const GoldenDeviceConfig lowEnd = GoldenDeviceConfig(
    id: 'low_end',
    folderName: 'LOW_END',
    displayName: 'Low-end profile',
    platform: TargetPlatform.android,
    logicalWidth: 320,
    logicalHeight: 568,
    physicalWidth: 480,
    physicalHeight: 852,
    devicePixelRatio: 1.5,
    safeTop: 24,
    safeBottom: 0,
    keyboardInset: 220,
    specNote:
        'Synthetic low-end profile for wrapping and overflow. Not a physical device.',
  );

  /// Synthetic large phone. Not a specific handset.
  static const GoldenDeviceConfig highEnd = GoldenDeviceConfig(
    id: 'high_end',
    folderName: 'HIGH_END',
    displayName: 'High-end profile',
    platform: TargetPlatform.android,
    logicalWidth: 480,
    logicalHeight: 1040,
    physicalWidth: 1440,
    physicalHeight: 3120,
    devicePixelRatio: 3,
    safeTop: 48,
    safeBottom: 34,
    keyboardInset: 380,
    specNote:
        'Synthetic high-end profile for a large modern panel. Not a physical device.',
  );
}
