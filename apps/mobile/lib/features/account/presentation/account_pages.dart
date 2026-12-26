import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/emailed_code_inbox.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/premium/purchase_after_sign_in.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// AndroidX `AUTOFILL_HINT_EMAIL_OTP`. Flutter's `oneTimeCode` maps to the SMS
/// hint on Android, which never matches a code delivered by email.
const String _androidEmailCodeHint = 'emailOTPCode';

final RegExp _sixDigitCode = RegExp(r'(?<!\d)\d{6}(?!\d)');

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
  AppLifecycleListener? _lifecycle;
  late final EmailedCodeInbox _inbox;
  String? _copiedCode;
  var _seconds = 60;
  String? _error;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _inbox = ref.read(emailedCodeInboxProvider)..listen(_useEmailedCode);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        return;
      }
      if (_seconds == 0) {
        return;
      }
      setState(() => _seconds -= 1);
    });
    // iOS offers the code from Mail above the keyboard. Android mail apps only
    // copy it, so offer the copied code when the user comes back.
    if (defaultTargetPlatform == TargetPlatform.android) {
      _lifecycle = AppLifecycleListener(onResume: _offerCopiedCode);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _inbox.stop(_useEmailedCode);
    _lifecycle?.dispose();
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

  Future<String?> _readCopiedCode() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    return _sixDigitCode.firstMatch(data?.text ?? '')?.group(0);
  }

  /// The person tapped the button in the email, so sign in without another tap.
  void _useEmailedCode(String code) {
    if (_busy) {
      return;
    }
    _fill(code);
    unawaited(_submit());
  }

  Future<void> _offerCopiedCode() async {
    if (_busy) {
      return;
    }
    final String? code = await _readCopiedCode();
    if (mounted) {
      setState(() => _copiedCode = code);
    }
  }

  Future<void> _paste() async {
    final String? code = await _readCopiedCode();
    if (mounted && code != null) {
      _fill(code);
    }
  }

  void _fill(String code) {
    _code.value = TextEditingValue(
      text: code,
      selection: TextSelection.collapsed(offset: code.length),
    );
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
      if (!mounted) {
        return;
      }
      setState(() {
        _seconds = 60;
        _copiedCode = null;
      });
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
        _Field(
          controller: _code,
          label: l10n.verificationCode,
          digits: true,
          autofillHints: defaultTargetPlatform == TargetPlatform.android
              ? const <String>[_androidEmailCodeHint]
              : const <String>[],
        ),
        if (_copiedCode case final String copied)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _code,
            builder: (BuildContext context, TextEditingValue value, _) {
              if (value.text == copied) {
                return const SizedBox.shrink();
              }
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: ActionChip(
                  avatar: const Icon(Icons.content_paste),
                  label: Text('${l10n.pasteCode} $copied'),
                  onPressed: () => _fill(copied),
                ),
              );
            },
          ),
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
    this.autofillHints = const <String>[],
  });

  final TextEditingController controller;
  final String label;
  final bool digits;
  final Iterable<String> autofillHints;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: digits ? TextInputType.number : TextInputType.text,
        autocorrect: !digits,
        autofillHints: autofillHints,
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
