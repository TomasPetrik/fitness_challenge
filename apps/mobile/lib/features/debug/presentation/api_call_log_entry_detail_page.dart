import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/core/debug/api_call_body.dart';
import 'package:fitness_challenge/core/debug/api_call_log.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ApiCallLogEntryDetailPage extends StatelessWidget {
  const ApiCallLogEntryDetailPage({required this.entry, super.key});

  final ApiCallRecord entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final String title = '${entry.method} ${entry.statusCode ?? '—'}';
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(
        darkTitle: title,
        lightTitle: title,
        showCrest: false,
        showProfile: false,
      ),
      body: ListView(
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 24),
        ),
        children: <Widget>[
          _MetaLine(
            label: entry.path,
            palette: palette,
          ),
          _MetaLine(
            label:
                '${entry.durationMs} ms · '
                '${formatApiCallBodySize(entry.responseBodyBytes)} · '
                '${DateFormat.Hms().format(entry.timestamp)}',
            palette: palette,
          ),
          const SizedBox(height: 16),
          _BodyCard(
            title: l10n.debugApiLogRequest,
            body: entry.requestBody,
            emptyLabel: l10n.debugApiLogNoBody,
            palette: palette,
          ),
          const SizedBox(height: 12),
          _BodyCard(
            title: l10n.debugApiLogResponse,
            body: entry.responseBody,
            emptyLabel: l10n.debugApiLogNoBody,
            palette: palette,
          ),
        ],
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.label, required this.palette});

  final String label;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SelectableText(
        label,
        style: TextStyle(fontSize: 13, color: palette.onSurfaceVariant),
      ),
    );
  }
}

class _BodyCard extends StatelessWidget {
  const _BodyCard({
    required this.title,
    required this.body,
    required this.emptyLabel,
    required this.palette,
  });

  final String title;
  final String? body;
  final String emptyLabel;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String text =
        body == null || body!.isEmpty ? emptyLabel : body!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: palette.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              text,
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                fontFamily: 'monospace',
                color: palette.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}