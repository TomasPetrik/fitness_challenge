import 'dart:async';

import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  List<AccountDeviceSession> _sessions = const <AccountDeviceSession>[];
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_load());
    });
  }

  Future<void> _load() async {
    await ref.read(accountControllerProvider.notifier).refresh();
    try {
      final List<AccountDeviceSession> sessions = await ref
          .read(accountControllerProvider.notifier)
          .sessions();
      if (mounted) {
        setState(() => _sessions = sessions);
      }
    } on AuthFailure catch (error) {
      if (mounted) {
        setState(() => _error = error.code);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AccountSession? session = ref
        .watch(accountControllerProvider)
        .asData
        ?.value;
    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.accountSection)),
        body: Center(child: Text(l10n.signIn)),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountSection)),
      body: ListView(
        children: <Widget>[
          ListTile(title: Text(session.email)),
          ListTile(
            title: Text(session.premium ? l10n.premiumOn : l10n.premiumOff),
          ),
          ListTile(title: Text(l10n.myPrograms)),
          if (session.programs.isEmpty)
            ListTile(title: Text(l10n.noPrograms))
          else
            for (final PurchasedProgram program in session.programs)
              ListTile(
                title: Text(program.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/settings/programs/${program.id}'),
              ),
          ListTile(title: Text(l10n.sessions)),
          for (final AccountDeviceSession item in _sessions)
            ListTile(
              title: Text(item.label.isEmpty ? l10n.thisPhone : item.label),
              subtitle: item.current ? Text(l10n.thisPhone) : null,
              trailing: TextButton(
                onPressed: () async {
                  await ref
                      .read(accountControllerProvider.notifier)
                      .revokeSession(item.id, current: item.current);
                  if (item.current) {
                    await ref.read(entryFlowProvider).leave();
                  } else if (mounted) {
                    await _load();
                  }
                },
                child: Text(l10n.revokeSession),
              ),
            ),
          if (_error != null) ListTile(title: Text(l10n.downloadFailed)),
          ListTile(
            title: Text(l10n.signOut),
            onTap: () async {
              await ref.read(entryFlowProvider).leave();
              if (context.mounted) {
                context.go('/settings');
              }
            },
          ),
          ListTile(
            title: Text(l10n.signOutEverywhere),
            onTap: () async {
              await ref.read(entryFlowProvider).leave(everywhere: true);
              if (context.mounted) {
                context.go('/settings');
              }
            },
          ),
        ],
      ),
    );
  }
}

class ProgramPage extends ConsumerStatefulWidget {
  const ProgramPage({required this.productId, super.key});

  final String productId;

  @override
  ConsumerState<ProgramPage> createState() => _ProgramPageState();
}

class _ProgramPageState extends ConsumerState<ProgramPage> {
  String? _error;
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AccountSession? session = ref
        .watch(accountControllerProvider)
        .asData
        ?.value;
    PurchasedProgram? program;
    if (session != null) {
      for (final PurchasedProgram item in session.programs) {
        if (item.id == widget.productId) {
          program = item;
        }
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(program?.name ?? l10n.myPrograms)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (program == null)
              Text(l10n.noPrograms)
            else ...<Widget>[
              Text(program.name),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() {
                          _busy = true;
                          _error = null;
                        });
                        try {
                          await ref
                              .read(accountControllerProvider.notifier)
                              .shareProgram(widget.productId);
                        } on AuthFailure {
                          setState(() => _error = l10n.downloadFailed);
                        } finally {
                          if (mounted) {
                            setState(() => _busy = false);
                          }
                        }
                      },
                child: Text(l10n.downloadPdf),
              ),
            ],
            if (_error != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(_error!),
            ],
          ],
        ),
      ),
    );
  }
}
