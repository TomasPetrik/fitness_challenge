import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/theme/primary_cta.dart';
import 'package:flutter/material.dart';

/// Plnošírkové amber CTA (56 px, radius 8, Oswald 18) — len tam, kde tlačidlo
/// ide cez celú šírku obrazovky. Inde používaj [FilledButton] (téma, 48 px).
class PrimaryCtaButton extends StatelessWidget {
  const PrimaryCtaButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.fullWidth = true,
    this.shadow = true,
    this.uppercase = true,
    super.key,
  }) : icon = null;

  const PrimaryCtaButton.icon({
    required IconData icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.fullWidth = true,
    this.shadow = true,
    this.uppercase = true,
    super.key,
  }) : icon = icon;

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final bool fullWidth;
  final bool shadow;
  final bool uppercase;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final String visibleLabel = uppercase ? label.toUpperCase() : label;
    final Color progressColor = primaryCtaForegroundColor(palette);

    final VoidCallback? effectiveOnPressed = busy
        ? () {}
        : onPressed;

    Widget button = icon == null
      ? FilledButton(
          onPressed: effectiveOnPressed,
          style: primaryCtaButtonStyle(palette, text),
          child: busy
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: progressColor,
                    backgroundColor: progressColor.withValues(alpha: 0.22),
                  ),
                )
              : Text(visibleLabel, textAlign: TextAlign.center),
        )
      : FilledButton.icon(
          onPressed: effectiveOnPressed,
          style: primaryCtaButtonStyle(palette, text),
          icon: busy
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: progressColor,
                    backgroundColor: progressColor.withValues(alpha: 0.22),
                  ),
                )
              : Icon(icon, size: 20),
          label: Text(visibleLabel),
        );

    if (shadow) {
      button = DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: primaryCtaShadow(palette),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: button,
      );
    }

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}