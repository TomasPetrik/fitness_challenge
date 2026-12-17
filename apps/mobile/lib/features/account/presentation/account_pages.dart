import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/premium/purchase_after_sign_in.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class VerificationCodePage extends ConsumerStatefulWidget {
  const VerificationCodePage({
    required this.email,
    required this.purpose,
    super.key,
  });

  final String email;
  final String purpose;

  @override
  ConsumerState<VerificationCodePage> createState() =>
      _VerificationCodePageState();
}

class _VerificationCodePageState extends ConsumerState<VerificationCodePage> {
  final TextEditingController _code = TextEditingController();
  Timer? _timer;
  var _seconds = 60;
  String? _error;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        return;
      }
      if (_seconds == 0) {
        return;
      }
      setState(() => _seconds -= 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final EntryFlow flow = ref.read(entryFlowProvider);
    final AccountController account = ref.read(
      accountControllerProvider.notifier,
    );
    final String email = widget.email;
    final String code = _code.text.trim();
    final String purpose = widget.purpose;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await flow.holdForSignIn();
      await account.verifyCode(email, code, purpose);
      await flow.reconcile();
      if (!mounted) {
        return;
      }
      if (goToPaywallIfPurchasePending(context, ref)) {
        return;
      }
      if (goToPaywallIfActivatePending(context, ref)) {
        return;
      }
      context.go('/');
    } on AuthFailure catch (error) {
      await flow.releaseHold();
      if (!mounted) {
        return;
      }
      setState(() => _error = authMessage(context.l10n, error.code));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _paste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    final RegExpMatch? match = RegExp(r'\d{6}').firstMatch(data?.text ?? '');
    if (match != null) {
      _code.text = match.group(0)!;
    }
  }

  Future<void> _resend() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountControllerProvider.notifier)
          .requestCode(widget.email, widget.purpose);
      setState(() => _seconds = 60);
    } on AuthFailure catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = authMessage(context.l10n, error.code));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return _AccountScaffold(
      title: l10n.verificationCode,
      busy: _busy,
      busyMessage: l10n.signingInProgress,
      error: _error,
      onSubmit: _submit,
      submitLabel: l10n.paywallContinue,
      children: <Widget>[
        Text(widget.email),
        const SizedBox(height: 16),
        _Field(controller: _code, label: l10n.verificationCode, digits: true),
        Row(
          children: <Widget>[
            TextButton(onPressed: _paste, child: Text(l10n.pasteCode)),
            TextButton(
              onPressed: _seconds == 0 && !_busy ? _resend : null,
              child: Text(
                _seconds == 0 ? l10n.resendCode : l10n.resendIn(_seconds),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Account deletion with the same confirmations as before Settings split.
Future<void> confirmAccountDeletion(
  BuildContext context,
  WidgetRef ref, {
  required bool hasPurchase,
}) async {
  final AppLocalizations l10n = context.l10n;
  final bool? yes = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(l10n.deleteAccountTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.deleteAccountBody),
            if (hasPurchase) ...<Widget>[
              const SizedBox(height: 12),
              Text(l10n.deleteAccountPurchase),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteAccountConfirm),
          ),
        ],
      );
    },
  );
  if (yes == true) {
    await ref.read(entryFlowProvider).leave(deleteAccount: true);
  }
}

class _AccountScaffold extends StatelessWidget {
  const _AccountScaffold({
    required this.title,
    required this.children,
    required this.submitLabel,
    required this.busy,
    required this.onSubmit,
    this.busyMessage,
    this.error,
  });

  final String title;
  final List<Widget> children;
  final String submitLabel;
  final bool busy;
  final String? busyMessage;
  final Future<void> Function()? onSubmit;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: busy
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  color: palette.amber,
                  backgroundColor: palette.surfaceHigh,
                ),
              )
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          IgnorePointer(
            ignoring: busy,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
          if (busy && busyMessage != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              busyMessage!,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
          if (error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(error!, style: TextStyle(color: AppPalette.of(context).rest)),
          ],
          if (onSubmit != null) ...<Widget>[
            const SizedBox(height: 16),
            PrimaryCtaButton(
              label: submitLabel,
              busy: busy,
              shadow: false,
              uppercase: false,
              onPressed: () => onSubmit!(),
            ),
          ],
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.digits = false,
  });

  final TextEditingController controller;
  final String label;
  final bool digits;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: digits ? TextInputType.number : TextInputType.text,
        autocorrect: !digits,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

String authMessage(AppLocalizations l10n, String code) {
  return switch (code) {
    'invalid_credentials' => l10n.wrongCode,
    'expired_code' => l10n.expiredCode,
    'too_many_attempts' => l10n.tooManyAttempts,
    'rate_limited' => l10n.rateLimited,
    'account_link_conflict' => l10n.linkConflict,
    'auth_unconfigured' => l10n.authUnavailable,
    'invalid_request' => l10n.invalidAuth,
    _ => l10n.authUnavailable,
  };
}
