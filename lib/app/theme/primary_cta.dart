import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:flutter/material.dart';

TextStyle appFontWght(TextStyle base, FontWeight weight) {
  return base.copyWith(
    fontWeight: weight,
    fontVariations: <FontVariation>[
      FontVariation('wght', weight.value.toDouble()),
    ],
  );
}

Color primaryCtaForegroundColor(AppPalette palette) {
  return palette.brightness == Brightness.dark
      ? palette.canvas
      : palette.onAmber;
}

TextStyle primaryCtaTextStyle(TextTheme text, AppPalette palette) {
  return appFontWght(
    text.headlineSmall!.copyWith(
      fontFamily: 'Oswald',
      fontSize: 18,
      height: 1.2,
      letterSpacing: 18 * 0.02,
      color: primaryCtaForegroundColor(palette),
    ),
    FontWeight.w700,
  );
}

ButtonStyle primaryCtaButtonStyle(AppPalette palette, TextTheme text) {
  final Color foreground = primaryCtaForegroundColor(palette);
  return FilledButton.styleFrom(
    backgroundColor: palette.amber,
    foregroundColor: foreground,
    disabledBackgroundColor: palette.surfaceBright,
    disabledForegroundColor: palette.onSurfaceVariant,
    minimumSize: const Size.fromHeight(56),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    elevation: 0,
    shadowColor: palette.amber.withValues(alpha: 0.1),
    textStyle: primaryCtaTextStyle(text, palette).copyWith(color: null),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
  );
}

List<BoxShadow> primaryCtaShadow(AppPalette palette) {
  return <BoxShadow>[
    BoxShadow(
      color: palette.amber.withValues(alpha: 0.1),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
}