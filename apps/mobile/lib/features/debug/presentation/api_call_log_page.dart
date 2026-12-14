import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/core/debug/api_call_body.dart';
import 'package:fitness_challenge/core/debug/api_call_log.dart';
import 'package:fitness_challenge/features/debug/api_call_log_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class ApiCallLogPage extends ConsumerWidget {
  const ApiCallLogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ApiCallLogUiState ui = ref.watch(apiCallLogProvider);
    final List<ApiCallRecord> entries = ui.entries;
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final timeFormat = DateFormat.Hms();
    final String title = '${l10n.debugApiLogTitle} (${entries.length})';
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.page(
        darkTitle: title,
        lightTitle: title,
        showCrest: false,
        showProfile: false,
        actions: <Widget>[
          IconButton(
            tooltip: l10n.debugApiLogUpload,
            icon: ui.busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined),
            onPressed: entries.isEmpty || ui.busy
                ? null
                : () => unawaited(
                    ref.read(apiCallLogProvider.notifier).upload(),
                  ),
          ),
          IconButton(
            tooltip: l10n.debugApiLogClear,
            icon: const Icon(Icons.delete_outline),
            onPressed: ui.busy
                ? null
                : () => unawaited(
                    ref.read(apiCallLogProvider.notifier).clearAll(),
                  ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (ui.error)
            Material(
              color: palette.rest.withValues(alpha: 0.15),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  l10n.debugApiLogActionFailed,
                  style: TextStyle(color: palette.rest),
                ),
              ),
            ),
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Text(
                      l10n.debugApiLogEmpty,
                      style: TextStyle(color: palette.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    padding: glassContentPadding(
                      context,
                      const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    ),
                    itemCount: entries.length,
                    separatorBuilder: (_, int index) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final ApiCallRecord entry = entries[index];
                      return _ApiCallTile(entry: entry, timeFormat: timeFormat);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ApiCallTile extends StatelessWidget {
  const _ApiCallTile({required this.entry, required this.timeFormat});

  final ApiCallRecord entry;
  final DateFormat timeFormat;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int? status = entry.statusCode;
    final Color statusColor;
    if (status == null) {
      statusColor = palette.onSurfaceVariant;
    } else if (status >= 200 && status < 300) {
      statusColor = palette.zone2;
    } else if (status >= 400) {
      statusColor = palette.rest;
    } else {
      statusColor = palette.onSurfaceVariant;
    }
    final String statusLabel = status?.toString() ?? '—';
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.outlineVariant.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/debug/api-log/detail', extra: entry),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          entry.method,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${entry.durationMs} ms',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.path,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: palette.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${timeFormat.format(entry.timestamp)} · '
                      '${formatApiCallBodySize(entry.responseBodyBytes)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: palette.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}