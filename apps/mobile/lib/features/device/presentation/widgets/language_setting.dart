import 'dart:async';

import 'package:fitness_challenge/app/locale/app_language.dart';
import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current language on the settings screen. Change opens the country picker.
class LanguageSettingTile extends ConsumerWidget {
  const LanguageSettingTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Locale? override = ref.watch(localeProvider);
    final AppLanguage language = appLanguageFor(
      resolveAppLocale(
        override ?? WidgetsBinding.instance.platformDispatcher.locale,
      ).languageCode,
    );
    final AppLocalizations l10n = context.l10n;
    return _LanguageLine(
      language: language,
      subtitle: override == null ? l10n.languageSystem : null,
      trailing: _ChangeLabel(l10n.change),
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      onTap: () {
        unawaited(_showLanguageDialog(context));
      },
    );
  }
}

class _ChangeLabel extends StatelessWidget {
  const _ChangeLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: palette.gold,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        Icon(Icons.chevron_right, color: palette.gold),
      ],
    );
  }
}

Future<void> _showLanguageDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) => const _LanguageDialog(),
  );
}

class _LanguageDialog extends ConsumerWidget {
  const _LanguageDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Locale? override = ref.watch(localeProvider);
    final AppLocalizations l10n = context.l10n;
    final AppLanguage phone = appLanguageFor(
      resolveAppLocale(
        WidgetsBinding.instance.platformDispatcher.locale,
      ).languageCode,
    );
    final List<_LanguageChoice> choices = <_LanguageChoice>[
      _LanguageChoice(
        code: null,
        language: phone,
        subtitle: l10n.languageSystem,
      ),
      for (final AppLanguage language in appLanguages)
        _LanguageChoice(code: language.code, language: language),
    ];
    final LocaleController notifier = ref.read(localeProvider.notifier);
    return AlertDialog(
      title: Text(l10n.language),
      contentPadding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var index = 0; index < choices.length; index++) ...<Widget>[
            if (index == 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Divider(),
              ),
            _LanguageLine(
              language: choices[index].language,
              subtitle: choices[index].subtitle,
              selected: choices[index].code == override?.languageCode,
              onTap: () {
                unawaited(notifier.setLanguage(choices[index].code));
                Navigator.of(context).pop();
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _LanguageChoice {
  const _LanguageChoice({
    required this.code,
    required this.language,
    this.subtitle,
  });

  final String? code;
  final AppLanguage language;
  final String? subtitle;
}

class _LanguageLine extends StatelessWidget {
  const _LanguageLine({
    required this.language,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.selected = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
  });

  final AppLanguage language;
  final String? subtitle;
  final Widget? trailing;
  final bool selected;
  final EdgeInsets padding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ThemeData theme = Theme.of(context);
    return Material(
      color: selected
          ? palette.amber.withValues(alpha: 0.14)
          : const Color(0x00000000),
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: Row(
            children: <Widget>[
              _CountryFlag(language.countryCode),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      language.countryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle case final String detail)
                      Text(
                        detail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
              if (selected) Icon(Icons.check, color: palette.amber),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryFlag extends StatelessWidget {
  const _CountryFlag(this.countryCode);

  final String countryCode;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 20,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(2)),
          border: Border.all(
            color: AppPalette.of(context).outlineVariant,
            width: 0.6,
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(2)),
          child: CustomPaint(painter: _FlagPainter(countryCode)),
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.countryCode);

  final String countryCode;

  @override
  void paint(Canvas canvas, Size size) {
    switch (countryCode.toUpperCase()) {
      case 'SK':
        _slovakia(canvas, size);
      case 'GB':
        _unitedKingdom(canvas, size);
      case 'RU':
        _russia(canvas, size);
      case 'SA':
        _saudiArabia(canvas, size);
      default:
        canvas.drawRect(
          Offset.zero & size,
          Paint()..color = const Color(0xFF8E99A8),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _FlagPainter oldDelegate) {
    return oldDelegate.countryCode != countryCode;
  }
}

void _stripes(Canvas canvas, Size size, List<Color> colors) {
  final double band = size.height / colors.length;
  for (var i = 0; i < colors.length; i++) {
    canvas.drawRect(
      Rect.fromLTWH(0, band * i, size.width, band),
      Paint()..color = colors[i],
    );
  }
}

void _slovakia(Canvas canvas, Size size) {
  const Color blue = Color(0xFF0B4EA2);
  const Color red = Color(0xFFEE1C25);
  _stripes(canvas, size, const <Color>[Color(0xFFFFFFFF), blue, red]);
  final double left = size.width * 0.08;
  final double top = size.height * 0.06;
  final double shieldW = size.width * 0.30;
  final double shieldH = size.height * 0.86;
  final Path shield = Path()
    ..moveTo(left, top)
    ..lineTo(left + shieldW, top)
    ..lineTo(left + shieldW, top + shieldH * 0.68)
    ..lineTo(left + shieldW / 2, top + shieldH)
    ..lineTo(left, top + shieldH * 0.68)
    ..close();
  canvas.save();
  canvas.clipPath(shield);
  canvas.drawPath(shield, Paint()..color = red);
  final Path hills = Path()
    ..moveTo(left, top + shieldH * 0.78)
    ..quadraticBezierTo(
      left + shieldW * 0.18,
      top + shieldH * 0.52,
      left + shieldW * 0.34,
      top + shieldH * 0.72,
    )
    ..quadraticBezierTo(
      left + shieldW * 0.55,
      top + shieldH * 0.92,
      left + shieldW * 0.66,
      top + shieldH * 0.62,
    )
    ..quadraticBezierTo(
      left + shieldW * 0.82,
      top + shieldH * 0.4,
      left + shieldW,
      top + shieldH * 0.7,
    )
    ..lineTo(left + shieldW, top + shieldH)
    ..lineTo(left, top + shieldH)
    ..close();
  canvas.drawPath(hills, Paint()..color = blue);
  final double cx = left + shieldW / 2;
  final Paint cross = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..strokeWidth = shieldW * 0.12
    ..strokeCap = StrokeCap.square;
  final double crossTop = top + shieldH * 0.1;
  canvas.drawLine(
    Offset(cx, crossTop),
    Offset(cx, top + shieldH * 0.56),
    cross,
  );
  canvas.drawLine(
    Offset(cx - shieldW * 0.22, crossTop + shieldH * 0.08),
    Offset(cx + shieldW * 0.22, crossTop + shieldH * 0.08),
    cross,
  );
  canvas.drawLine(
    Offset(cx - shieldW * 0.3, crossTop + shieldH * 0.22),
    Offset(cx + shieldW * 0.3, crossTop + shieldH * 0.22),
    cross,
  );
  canvas.restore();
  canvas.drawPath(
    shield,
    Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7,
  );
}

void _russia(Canvas canvas, Size size) {
  _stripes(canvas, size, const <Color>[
    Color(0xFFFFFFFF),
    Color(0xFF0039A6),
    Color(0xFFD52B1E),
  ]);
}

void _saudiArabia(Canvas canvas, Size size) {
  canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF006C35));
  final Paint white = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..strokeWidth = size.height * 0.08
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  final double y = size.height * 0.38;
  canvas.drawLine(
    Offset(size.width * 0.18, y),
    Offset(size.width * 0.82, y),
    white,
  );
  final Path sword = Path()
    ..moveTo(size.width * 0.16, size.height * 0.68)
    ..lineTo(size.width * 0.78, size.height * 0.68)
    ..lineTo(size.width * 0.86, size.height * 0.6);
  canvas.drawPath(sword, white);
}

void _unitedKingdom(Canvas canvas, Size size) {
  const Color blue = Color(0xFF012169);
  const Color red = Color(0xFFC8102E);
  canvas.drawRect(Offset.zero & size, Paint()..color = blue);
  final Paint white = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..strokeWidth = size.height * 0.28
    ..strokeCap = StrokeCap.square;
  final Paint redSaltire = Paint()
    ..color = red
    ..strokeWidth = size.height * 0.12
    ..strokeCap = StrokeCap.square;
  canvas.drawLine(Offset.zero, Offset(size.width, size.height), white);
  canvas.drawLine(Offset(0, size.height), Offset(size.width, 0), white);
  canvas.drawLine(Offset.zero, Offset(size.width, size.height), redSaltire);
  canvas.drawLine(Offset(0, size.height), Offset(size.width, 0), redSaltire);
  final Paint bar = Paint()..color = const Color(0xFFFFFFFF);
  canvas.drawRect(
    Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.22,
      height: size.height,
    ),
    bar,
  );
  canvas.drawRect(
    Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width,
      height: size.height * 0.34,
    ),
    bar,
  );
  final Paint cross = Paint()..color = red;
  canvas.drawRect(
    Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.12,
      height: size.height,
    ),
    cross,
  );
  canvas.drawRect(
    Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width,
      height: size.height * 0.2,
    ),
    cross,
  );
}
