import 'dart:async';
import 'dart:io';

import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfx/pdfx.dart';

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
  PdfControllerPinch? _pdf;
  File? _file;
  String? _error;
  var _saving = false;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_open());
    });
  }

  @override
  void dispose() {
    _pdf?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    try {
      final File file = await ref
          .read(accountControllerProvider.notifier)
          .programPdf(widget.productId);
      final PdfControllerPinch pdf = PdfControllerPinch(
        document: PdfDocument.openFile(file.path),
      );
      if (!mounted) {
        pdf.dispose();
        return;
      }
      setState(() {
        _file = file;
        _pdf = pdf;
        _loading = false;
      });
    } on AuthFailure {
      _showFailure();
    } on FileSystemException {
      _showFailure();
    }
  }

  void _showFailure() {
    if (!mounted) {
      return;
    }
    setState(() {
      _error = context.l10n.downloadFailed;
      _loading = false;
    });
  }

  Future<void> _save(BuildContext buttonContext, String name) async {
    final File? file = _file;
    if (file == null || _saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(accountControllerProvider.notifier)
          .shareProgramFile(
            file,
            name: name,
            sharePositionOrigin: _shareOrigin(buttonContext),
          );
    } on AuthFailure {
      _showFailure();
    } on FileSystemException {
      _showFailure();
    } on PlatformException {
      _showFailure();
    } finally {
      if (mounted) {
        setState(() => _saving = false);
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
    PurchasedProgram? program;
    if (session != null) {
      for (final PurchasedProgram item in session.programs) {
        if (item.id == widget.productId) {
          program = item;
        }
      }
    }
    final String title = program?.name ?? l10n.myPrograms;
    final PdfControllerPinch? pdf = _pdf;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: pdf == null
                ? Center(
                    child: _loading
                        ? const CircularProgressIndicator()
                        : Text(_error ?? l10n.downloadFailed),
                  )
                : PdfViewPinch(
                    controller: pdf,
                    padding: 0,
                    backgroundDecoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                    ),
                    onDocumentError: (Object _) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _showFailure();
                      });
                    },
                  ),
          ),
          if (_error != null && pdf != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(_error!),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Builder(
                builder: (BuildContext buttonContext) {
                  return FilledButton(
                    onPressed: _file == null || _saving
                        ? null
                        : () {
                            unawaited(_save(buttonContext, title));
                          },
                    child: Text(l10n.downloadPdf),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Rect _shareOrigin(BuildContext context) {
  final RenderObject? object = context.findRenderObject();
  if (object is! RenderBox || !object.hasSize) {
    return const Rect.fromLTWH(0, 0, 1, 1);
  }
  final Rect rect = object.localToGlobal(Offset.zero) & object.size;
  if (rect.isEmpty) {
    return const Rect.fromLTWH(0, 0, 1, 1);
  }
  return rect;
}
