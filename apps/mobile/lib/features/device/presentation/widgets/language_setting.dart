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
              _CountryFlag(language.flag),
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
  const _CountryFlag(this.flag);

  final String flag;

  @override
  Widget build(BuildContext context) {
    return Text(flag, style: const TextStyle(fontSize: 28, height: 1));
  }
}
