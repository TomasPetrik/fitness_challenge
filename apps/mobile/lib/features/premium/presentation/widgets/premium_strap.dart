import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Purple mark used wherever a feature waits for Premium.
const Color premiumMark = Color(0xFF7C3AED);

class PremiumStrap extends StatelessWidget {
  const PremiumStrap({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: premiumMark,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: large ? 16 : 4,
          vertical: large ? 4 : 1,
        ),
        child: Text(
          'PREMIUM',
          style: TextStyle(
            color: const Color(0xFFFFFFFF),
            fontFamily: AppFonts.display,
            fontSize: large ? 13 : 8,
            height: 1.1,
            fontWeight: FontWeight.w700,
            letterSpacing: large ? 0.8 : 0.4,
          ),
        ),
      ),
    );
  }
}
