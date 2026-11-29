import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Colors, type, and surfaces from the Stitch design
/// "Competition Precision Calisthenics".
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
}

abstract final class AppFonts {
  static const String display = 'Oswald';
  static const String body = 'Plus Jakarta Sans';
}

abstract final class AppTheme {
  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.amber,
      onPrimary: AppColors.onAmber,
      primaryContainer: AppColors.gold,
      onPrimaryContainer: AppColors.onAmber,
      secondary: AppColors.gold,
      onSecondary: AppColors.onAmber,
      secondaryContainer: Color(0xFF724700),
      onSecondaryContainer: Color(0xFFF4B76B),
      tertiary: AppColors.rest,
      onTertiary: AppColors.onRest,
      tertiaryContainer: Color(0xFF8D000C),
      onTertiaryContainer: Color(0xFFFFBCB5),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: AppColors.canvas,
      onSurface: AppColors.onSurface,
      surfaceDim: AppColors.shell,
      surfaceBright: AppColors.surfaceBright,
      surfaceContainerLowest: AppColors.canvas,
      surfaceContainerLow: AppColors.surfaceLow,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: AppColors.surfaceHighest,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: AppColors.onSurface,
      onInverseSurface: Color(0xFF2C303A),
      inversePrimary: Color(0xFF855300),
      surfaceTint: AppColors.gold,
    );

    final text = _textTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      canvasColor: AppColors.canvas,
      dividerColor: AppColors.outlineVariant,
      textTheme: text,
      primaryTextTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.canvas,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: text.titleLarge,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
      ),
      iconTheme: const IconThemeData(color: AppColors.onSurface),
      cardTheme: const CardThemeData(
        color: AppColors.surfaceLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          side: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceHigh,
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceHigh,
        contentTextStyle: text.bodyMedium,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.amber,
          foregroundColor: AppColors.onAmber,
          disabledBackgroundColor: AppColors.surfaceBright,
          disabledForegroundColor: AppColors.onSurfaceVariant,
          textStyle: text.labelLarge?.copyWith(fontFamily: AppFonts.display),
          minimumSize: const Size(64, 48),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.gold,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurface,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.outlineVariant),
          textStyle: text.labelLarge,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.onSurface),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.amber;
            }
            return AppColors.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.onAmber;
            }
            return AppColors.onSurface;
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppColors.outlineVariant),
          ),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ),
          textStyle: WidgetStatePropertyAll(text.labelMedium),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceBright,
        selectedColor: AppColors.amber,
        disabledColor: AppColors.surfaceHigh,
        labelStyle: text.labelMedium!.copyWith(color: AppColors.onSurface),
        secondaryLabelStyle: text.labelMedium!.copyWith(
          color: AppColors.onAmber,
        ),
        side: const BorderSide(color: AppColors.outlineVariant),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        showCheckmark: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.shell,
        labelStyle: text.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
        hintStyle: text.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.outlineVariant),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.amber),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.amber;
          }
          return AppColors.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.amber.withValues(alpha: 0.4);
          }
          return AppColors.surfaceBright;
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.amber,
        linearTrackColor: AppColors.surfaceBright,
        circularTrackColor: AppColors.surfaceHigh,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.gold,
        textColor: AppColors.onSurface,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        textStyle: text.bodySmall,
      ),
    );
  }

  /// Ink that stays readable on a work or rest fill.
  static Color onPhase(Color? phase) {
    if (phase == restPhase) {
      return AppColors.onRest;
    }
    if (phase == workPhase) {
      return AppColors.onAmber;
    }
    return AppColors.onSurface;
  }

  static const Color workPhase = AppColors.amber;
  static const Color restPhase = AppColors.rest;
  static const Color ringTrack = AppColors.surfaceHigh;
}

TextTheme _textTheme(ColorScheme scheme) {
  TextStyle display(double size, FontWeight weight, double em) {
    return TextStyle(
      fontFamily: AppFonts.display,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      fontSize: size,
      height: 1,
      letterSpacing: size * em,
      color: scheme.onSurface,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  TextStyle headline(double size, FontWeight weight, double em, double height) {
    return TextStyle(
      fontFamily: AppFonts.display,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      fontSize: size,
      height: height,
      letterSpacing: size * em,
      color: scheme.onSurface,
    );
  }

  TextStyle body(double size, FontWeight weight, double height) {
    return TextStyle(
      fontFamily: AppFonts.body,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      fontSize: size,
      height: height,
      color: scheme.onSurface,
    );
  }

  TextStyle label(double size, FontWeight weight, double em) {
    return TextStyle(
      fontFamily: AppFonts.body,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      fontSize: size,
      height: 1.3,
      letterSpacing: size * em,
      color: scheme.onSurface,
    );
  }

  return TextTheme(
    displayLarge: display(64, FontWeight.w700, -0.02),
    displayMedium: display(48, FontWeight.w700, 0.04),
    displaySmall: display(32, FontWeight.w700, 0.04),
    headlineLarge: headline(28, FontWeight.w600, 0.03, 34 / 28),
    headlineMedium: headline(22, FontWeight.w600, 0.02, 28 / 22),
    headlineSmall: headline(18, FontWeight.w600, 0.02, 24 / 18),
    titleLarge: headline(18, FontWeight.w600, 0.02, 24 / 18),
    titleMedium: headline(18, FontWeight.w600, 0.02, 24 / 18),
    titleSmall: label(14, FontWeight.w700, 0.05),
    bodyLarge: body(18, FontWeight.w400, 26 / 18),
    bodyMedium: body(15, FontWeight.w400, 22 / 15),
    bodySmall: body(13, FontWeight.w400, 18 / 13).copyWith(
      color: scheme.onSurfaceVariant,
    ),
    labelLarge: label(14, FontWeight.w700, 0.05),
    labelMedium: label(12, FontWeight.w600, 0.06),
    labelSmall: label(10, FontWeight.w700, 0.08).copyWith(
      color: scheme.onSurfaceVariant,
    ),
  );
}
