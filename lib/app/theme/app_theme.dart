import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

export 'package:fitness_challenge/app/theme/app_palette.dart';

abstract final class AppFonts {
  static const String display = 'Oswald';
  static const String body = 'Plus Jakarta Sans';
}

abstract final class AppTheme {
  static ThemeData get dark => _material(AppPalette.dark);

  static ThemeData get light => _material(AppPalette.light);

  static ThemeData _material(AppPalette palette) {
    final night = palette.brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: palette.brightness,
      primary: palette.amber,
      onPrimary: palette.onAmber,
      primaryContainer: palette.gold,
      onPrimaryContainer: palette.onAmber,
      secondary: palette.gold,
      onSecondary: palette.onAmber,
      secondaryContainer: night
          ? const Color(0xFF724700)
          : const Color(0xFFDAE2FD),
      onSecondaryContainer: night
          ? const Color(0xFFF4B76B)
          : const Color(0xFF5C647A),
      tertiary: palette.rest,
      onTertiary: palette.onRest,
      tertiaryContainer: night
          ? const Color(0xFF8D000C)
          : const Color(0xFFE02928),
      onTertiaryContainer: night
          ? const Color(0xFFFFBCB5)
          : const Color(0xFFFFFBFF),
      error: night ? const Color(0xFFFFB4AB) : const Color(0xFFBA1A1A),
      onError: night ? const Color(0xFF690005) : const Color(0xFFFFFFFF),
      errorContainer: night ? const Color(0xFF93000A) : const Color(0xFFFFDAD6),
      onErrorContainer: night
          ? const Color(0xFFFFDAD6)
          : const Color(0xFF93000A),
      surface: palette.canvas,
      onSurface: palette.onSurface,
      surfaceDim: palette.shell,
      surfaceBright: palette.surfaceBright,
      surfaceContainerLowest: palette.canvas,
      surfaceContainerLow: palette.surfaceLow,
      surfaceContainer: palette.surface,
      surfaceContainerHigh: palette.surfaceHigh,
      surfaceContainerHighest: palette.surfaceHighest,
      onSurfaceVariant: palette.onSurfaceVariant,
      outline: palette.outline,
      outlineVariant: palette.outlineVariant,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: night ? palette.onSurface : const Color(0xFF2D3133),
      onInverseSurface: night
          ? const Color(0xFF2C303A)
          : const Color(0xFFEFF1F3),
      inversePrimary: night ? const Color(0xFF855300) : const Color(0xFFFFB77D),
      surfaceTint: palette.gold,
    );

    final text = _textTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      canvasColor: palette.canvas,
      extensions: <ThemeExtension<dynamic>>[palette],
      dividerColor: palette.outlineVariant,
      textTheme: text,
      primaryTextTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
        shadowColor: const Color(0x00000000),
        foregroundColor: palette.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: night
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(color: palette.onSurface),
      ),
      iconTheme: IconThemeData(color: palette.onSurface),
      cardTheme: CardThemeData(
        color: palette.surfaceLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          side: BorderSide(color: palette.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surfaceHigh,
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.surfaceHigh,
        contentTextStyle: text.bodyMedium,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.amber,
          foregroundColor: palette.onAmber,
          disabledBackgroundColor: palette.surfaceBright,
          disabledForegroundColor: palette.onSurfaceVariant,
          textStyle: text.labelLarge?.copyWith(fontFamily: AppFonts.display),
          minimumSize: const Size(64, 48),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.gold,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.onSurface,
          backgroundColor: palette.surface,
          side: BorderSide(color: palette.outlineVariant),
          textStyle: text.labelLarge,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: palette.onSurface),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return palette.amber;
            }
            return palette.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return palette.onAmber;
            }
            return palette.onSurface;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: palette.outlineVariant),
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
        backgroundColor: palette.surfaceBright,
        selectedColor: palette.amber,
        disabledColor: palette.surfaceHigh,
        labelStyle: text.labelMedium!.copyWith(color: palette.onSurface),
        secondaryLabelStyle: text.labelMedium!.copyWith(color: palette.onAmber),
        side: BorderSide(color: palette.outlineVariant),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        showCheckmark: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.shell,
        labelStyle: text.bodyMedium?.copyWith(color: palette.onSurfaceVariant),
        hintStyle: text.bodyMedium?.copyWith(color: palette.onSurfaceVariant),
        border: OutlineInputBorder(
          borderSide: BorderSide(color: palette.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: palette.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: palette.amber),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return palette.amber;
          }
          return palette.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return palette.amber.withValues(alpha: 0.4);
          }
          return palette.surfaceBright;
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.amber,
        linearTrackColor: palette.surfaceBright,
        circularTrackColor: palette.surfaceHigh,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.gold,
        textColor: palette.onSurface,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: palette.onSurfaceVariant,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        backgroundColor: const Color(0x00000000),
        surfaceTintColor: const Color(0x00000000),
        indicatorColor: const Color(0x00000000),
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          return TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 10,
            height: 14 / 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: _navigationBarColor(palette, states),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          return IconThemeData(
            size: 22,
            color: _navigationBarColor(palette, states),
          );
        }),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.surfaceHigh,
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        textStyle: text.bodySmall,
      ),
    );
  }
}

Color _navigationBarColor(AppPalette palette, Set<WidgetState> states) {
  if (states.contains(WidgetState.disabled)) {
    return palette.onSurfaceVariant.withValues(alpha: 0.38);
  }
  if (states.contains(WidgetState.selected)) {
    return palette.amber;
  }
  return palette.onSurfaceVariant;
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
    bodySmall: body(
      13,
      FontWeight.w400,
      18 / 13,
    ).copyWith(color: scheme.onSurfaceVariant),
    labelLarge: label(14, FontWeight.w700, 0.05),
    labelMedium: label(12, FontWeight.w600, 0.06),
    labelSmall: label(
      10,
      FontWeight.w700,
      0.08,
    ).copyWith(color: scheme.onSurfaceVariant),
  );
}
