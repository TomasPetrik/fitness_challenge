import 'package:flutter/material.dart';

/// Dark surfaces from "Competition Precision Calisthenics".
abstract final class AppColors {
  static const Color canvas = Color(0xFF0A0E17);
  static const Color shell = Color(0xFF0F131C);
  static const Color surfaceLow = Color(0xFF181B25);
  static const Color surface = Color(0xFF1C1F29);
  static const Color surfaceHigh = Color(0xFF262A34);
  static const Color surfaceHighest = Color(0xFF31353F);
  static const Color surfaceBright = Color(0xFF353943);

  static const Color onSurface = Color(0xFFDFE2EF);
  static const Color onSurfaceVariant = Color(0xFFD8C3AD);
  static const Color outline = Color(0xFFA08E7A);
  static const Color outlineVariant = Color(0xFF534434);

  static const Color gold = Color(0xFFFFC174);
  static const Color amber = Color(0xFFF59E0B);
  static const Color onAmber = Color(0xFF472A00);
  static const Color rest = Color(0xFFE31C23);
  static const Color onRest = Color(0xFFFFFFFF);
  static const Color live = Color(0xFF7AD138);
  static const Color trace = Color(0xFFF7F7F7);

  static const Color zone1 = Color(0xFFCBD4D5);
  static const Color zone2 = Color(0xFF52D0EF);
  static const Color zone3 = Color(0xFF7AD138);
  static const Color zone4 = Color(0xFFF8CA22);
  static const Color zone5 = Color(0xFFE92F6F);
  static const Color zone1Band = Color(0xFF3B3E3C);
  static const Color zone2Band = Color(0xFF123C48);
  static const Color zone3Band = Color(0xFF203C08);
  static const Color zone4Band = Color(0xFF4A3804);
  static const Color zone5Band = Color(0xFF490A20);
}

/// Daylight surfaces from "Competition Precision Calisthenics - Pro Light".
abstract final class AppLightColors {
  static const Color canvas = Color(0xFFF8FAFC);
  static const Color shell = Color(0xFFF1F5F9);
  static const Color surfaceLow = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF1F5F9);
  static const Color surfaceHigh = Color(0xFFE2E8F0);
  static const Color surfaceHighest = Color(0xFFE0E3E5);
  static const Color surfaceBright = Color(0xFFF7F9FB);

  static const Color onSurface = Color(0xFF0F172A);
  static const Color onSurfaceVariant = Color(0xFF64748B);
  static const Color outline = Color(0xFF94A3B8);
  static const Color outlineVariant = Color(0xFFE2E8F0);

  static const Color gold = Color(0xFFB45309);
  static const Color amber = Color(0xFFD97706);
  static const Color onAmber = Color(0xFFFFFFFF);
  static const Color rest = Color(0xFFDC2626);
  static const Color onRest = Color(0xFFFFFFFF);
  static const Color live = Color(0xFF16A34A);
  static const Color trace = Color(0xFF0F172A);

  static const Color zone1 = Color(0xFF94A3B8);
  static const Color zone2 = Color(0xFF0284C7);
  static const Color zone3 = Color(0xFF16A34A);
  static const Color zone4 = Color(0xFFEA580C);
  static const Color zone5 = Color(0xFFDC2626);
  static const Color zone1Band = Color(0xFFE2E8F0);
  static const Color zone2Band = Color(0xFFE0F2FE);
  static const Color zone3Band = Color(0xFFDCFCE7);
  static const Color zone4Band = Color(0xFFFFEDD5);
  static const Color zone5Band = Color(0xFFFEE2E2);
}

/// Colors a screen reads so the same layout works in daylight and at night.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.canvas,
    required this.shell,
    required this.surfaceLow,
    required this.surface,
    required this.surfaceHigh,
    required this.surfaceHighest,
    required this.surfaceBright,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.gold,
    required this.amber,
    required this.onAmber,
    required this.rest,
    required this.onRest,
    required this.live,
    required this.trace,
    required this.zone1,
    required this.zone2,
    required this.zone3,
    required this.zone4,
    required this.zone5,
    required this.zone1Band,
    required this.zone2Band,
    required this.zone3Band,
    required this.zone4Band,
    required this.zone5Band,
  });

  static const AppPalette dark = AppPalette(
    brightness: Brightness.dark,
    canvas: AppColors.canvas,
    shell: AppColors.shell,
    surfaceLow: AppColors.surfaceLow,
    surface: AppColors.surface,
    surfaceHigh: AppColors.surfaceHigh,
    surfaceHighest: AppColors.surfaceHighest,
    surfaceBright: AppColors.surfaceBright,
    onSurface: AppColors.onSurface,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
    gold: AppColors.gold,
    amber: AppColors.amber,
    onAmber: AppColors.onAmber,
    rest: AppColors.rest,
    onRest: AppColors.onRest,
    live: AppColors.live,
    trace: AppColors.trace,
    zone1: AppColors.zone1,
    zone2: AppColors.zone2,
    zone3: AppColors.zone3,
    zone4: AppColors.zone4,
    zone5: AppColors.zone5,
    zone1Band: AppColors.zone1Band,
    zone2Band: AppColors.zone2Band,
    zone3Band: AppColors.zone3Band,
    zone4Band: AppColors.zone4Band,
    zone5Band: AppColors.zone5Band,
  );

  static const AppPalette light = AppPalette(
    brightness: Brightness.light,
    canvas: AppLightColors.canvas,
    shell: AppLightColors.shell,
    surfaceLow: AppLightColors.surfaceLow,
    surface: AppLightColors.surface,
    surfaceHigh: AppLightColors.surfaceHigh,
    surfaceHighest: AppLightColors.surfaceHighest,
    surfaceBright: AppLightColors.surfaceBright,
    onSurface: AppLightColors.onSurface,
    onSurfaceVariant: AppLightColors.onSurfaceVariant,
    outline: AppLightColors.outline,
    outlineVariant: AppLightColors.outlineVariant,
    gold: AppLightColors.gold,
    amber: AppLightColors.amber,
    onAmber: AppLightColors.onAmber,
    rest: AppLightColors.rest,
    onRest: AppLightColors.onRest,
    live: AppLightColors.live,
    trace: AppLightColors.trace,
    zone1: AppLightColors.zone1,
    zone2: AppLightColors.zone2,
    zone3: AppLightColors.zone3,
    zone4: AppLightColors.zone4,
    zone5: AppLightColors.zone5,
    zone1Band: AppLightColors.zone1Band,
    zone2Band: AppLightColors.zone2Band,
    zone3Band: AppLightColors.zone3Band,
    zone4Band: AppLightColors.zone4Band,
    zone5Band: AppLightColors.zone5Band,
  );

  final Brightness brightness;
  final Color canvas;
  final Color shell;
  final Color surfaceLow;
  final Color surface;
  final Color surfaceHigh;
  final Color surfaceHighest;
  final Color surfaceBright;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color gold;
  final Color amber;
  final Color onAmber;
  final Color rest;
  final Color onRest;
  final Color live;
  final Color trace;
  final Color zone1;
  final Color zone2;
  final Color zone3;
  final Color zone4;
  final Color zone5;
  final Color zone1Band;
  final Color zone2Band;
  final Color zone3Band;
  final Color zone4Band;
  final Color zone5Band;

  Color get ringTrack => surfaceHigh;

  Color zone(int number) {
    return switch (number) {
      1 => zone1,
      2 => zone2,
      3 => zone3,
      4 => zone4,
      _ => zone5,
    };
  }

  Color zoneBand(int number) {
    return switch (number) {
      1 => zone1Band,
      2 => zone2Band,
      3 => zone3Band,
      4 => zone4Band,
      _ => zone5Band,
    };
  }

  /// Ink that stays readable on a work or rest fill.
  Color onPhase(Color? phase) {
    if (phase == rest) {
      return onRest;
    }
    if (phase == amber) {
      return onAmber;
    }
    return onSurface;
  }

  static AppPalette of(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>();
    return palette ?? AppPalette.dark;
  }

  @override
  AppPalette copyWith({
    Brightness? brightness,
    Color? canvas,
    Color? shell,
    Color? surfaceLow,
    Color? surface,
    Color? surfaceHigh,
    Color? surfaceHighest,
    Color? surfaceBright,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineVariant,
    Color? gold,
    Color? amber,
    Color? onAmber,
    Color? rest,
    Color? onRest,
    Color? live,
    Color? trace,
    Color? zone1,
    Color? zone2,
    Color? zone3,
    Color? zone4,
    Color? zone5,
    Color? zone1Band,
    Color? zone2Band,
    Color? zone3Band,
    Color? zone4Band,
    Color? zone5Band,
  }) {
    return AppPalette(
      brightness: brightness ?? this.brightness,
      canvas: canvas ?? this.canvas,
      shell: shell ?? this.shell,
      surfaceLow: surfaceLow ?? this.surfaceLow,
      surface: surface ?? this.surface,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      surfaceHighest: surfaceHighest ?? this.surfaceHighest,
      surfaceBright: surfaceBright ?? this.surfaceBright,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      gold: gold ?? this.gold,
      amber: amber ?? this.amber,
      onAmber: onAmber ?? this.onAmber,
      rest: rest ?? this.rest,
      onRest: onRest ?? this.onRest,
      live: live ?? this.live,
      trace: trace ?? this.trace,
      zone1: zone1 ?? this.zone1,
      zone2: zone2 ?? this.zone2,
      zone3: zone3 ?? this.zone3,
      zone4: zone4 ?? this.zone4,
      zone5: zone5 ?? this.zone5,
      zone1Band: zone1Band ?? this.zone1Band,
      zone2Band: zone2Band ?? this.zone2Band,
      zone3Band: zone3Band ?? this.zone3Band,
      zone4Band: zone4Band ?? this.zone4Band,
      zone5Band: zone5Band ?? this.zone5Band,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      shell: Color.lerp(shell, other.shell, t)!,
      surfaceLow: Color.lerp(surfaceLow, other.surfaceLow, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      surfaceHighest: Color.lerp(surfaceHighest, other.surfaceHighest, t)!,
      surfaceBright: Color.lerp(surfaceBright, other.surfaceBright, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      onAmber: Color.lerp(onAmber, other.onAmber, t)!,
      rest: Color.lerp(rest, other.rest, t)!,
      onRest: Color.lerp(onRest, other.onRest, t)!,
      live: Color.lerp(live, other.live, t)!,
      trace: Color.lerp(trace, other.trace, t)!,
      zone1: Color.lerp(zone1, other.zone1, t)!,
      zone2: Color.lerp(zone2, other.zone2, t)!,
      zone3: Color.lerp(zone3, other.zone3, t)!,
      zone4: Color.lerp(zone4, other.zone4, t)!,
      zone5: Color.lerp(zone5, other.zone5, t)!,
      zone1Band: Color.lerp(zone1Band, other.zone1Band, t)!,
      zone2Band: Color.lerp(zone2Band, other.zone2Band, t)!,
      zone3Band: Color.lerp(zone3Band, other.zone3Band, t)!,
      zone4Band: Color.lerp(zone4Band, other.zone4Band, t)!,
      zone5Band: Color.lerp(zone5Band, other.zone5Band, t)!,
    );
  }
}
