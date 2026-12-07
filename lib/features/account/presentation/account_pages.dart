import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final EntryFlow flow = ref.read(entryFlowProvider);
    final AccountController account = ref.read(
      accountControllerProvider.notifier,
    );
    final String email = _email.text;
    final String password = _password.text;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await flow.holdForSignIn();
      await account.signIn(email, password);
      await flow.reconcile();
      if (mounted) {
        context.go('/');
      }
    } on AuthFailure catch (error) {
      if (error.code == 'verification_required' && mounted) {
        _openCode('login');
        return;
      }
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

  void _openCode(String purpose) {
    unawaited(
      context.push(
        '/settings/code?email=${Uri.encodeComponent(_email.text.trim())}&purpose=$purpose',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return _AccountScaffold(
      title: l10n.signIn,
      busy: _busy,
      error: _error,
      onSubmit: _submit,
      submitLabel: l10n.signIn,
      children: <Widget>[
        _Field(controller: _email, label: l10n.email, email: true),
        _Field(controller: _password, label: l10n.password, secret: true),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => context.push('/settings/forgot'),
            child: Text(l10n.forgotPassword),
          ),
        ),
      ],
    );
  }
}

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountControllerProvider.notifier)
          .register(_email.text, _password.text);
      if (mounted) {
        unawaited(
          context.push(
            '/settings/code?email=${Uri.encodeComponent(_email.text.trim())}&purpose=login',
          ),
        );
      }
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
      title: l10n.createAccount,
      busy: _busy,
      error: _error,
      onSubmit: _submit,
      submitLabel: l10n.createAccount,
      children: <Widget>[
        _Field(controller: _email, label: l10n.email, email: true),
        _Field(controller: _password, label: l10n.password, secret: true),
        Text(l10n.passwordHint),
      ],
    );
  }
}

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final TextEditingController _email = TextEditingController();
  String? _error;
  var _sent = false;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountControllerProvider.notifier)
          .forgotPassword(_email.text);
      setState(() => _sent = true);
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
      title: l10n.forgotPassword,
      busy: _busy,
      error: _error,
      onSubmit: _sent ? null : _submit,
      submitLabel: l10n.sendReset,
      children: <Widget>[
        if (_sent)
          Text(l10n.resetSent)
        else
          _Field(controller: _email, label: l10n.email, email: true),
      ],
    );
  }
}

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({required this.token, super.key});

  final String token;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  String? _error;
  var _done = false;
  var _busy = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppLocalizations l10n = context.l10n;
    if (_password.text != _confirm.text) {
      setState(() => _error = l10n.resetPasswordMismatch);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountControllerProvider.notifier)
          .resetPassword(widget.token, _password.text);
      setState(() => _done = true);
    } on AuthFailure catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = _resetMessage(l10n, error.code));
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
      title: l10n.resetPasswordTitle,
      busy: _busy,
      error: _error,
      onSubmit: widget.token.isEmpty
          ? null
          : _done
          ? () async => context.go('/settings/sign-in')
          : _submit,
      submitLabel: _done ? l10n.signIn : l10n.resetPasswordSave,
      children: <Widget>[
        if (widget.token.isEmpty)
          Text(l10n.resetPasswordInvalid)
        else if (_done)
          Text(l10n.resetPasswordDone)
        else ...<Widget>[
          Text(l10n.resetPasswordBody),
          const SizedBox(height: 16),
          _Field(controller: _password, label: l10n.password, secret: true),
          _Field(
            controller: _confirm,
            label: l10n.resetPasswordConfirm,
            secret: true,
          ),
          Text(l10n.passwordHint),
        ],
      ],
    );
  }
}

String _resetMessage(AppLocalizations l10n, String code) {
  return switch (code) {
    'invalid_credentials' || 'expired_code' => l10n.resetPasswordInvalid,
    'invalid_request' => l10n.invalidAuth,
    'rate_limited' => l10n.rateLimited,
    'auth_unconfigured' => l10n.authUnavailable,
    _ => l10n.authUnavailable,
  };
}

class UnlockPurchasePage extends ConsumerStatefulWidget {
  const UnlockPurchasePage({super.key});

  @override
  ConsumerState<UnlockPurchasePage> createState() => _UnlockPurchasePageState();
}

class _UnlockPurchasePageState extends ConsumerState<UnlockPurchasePage> {
  final TextEditingController _email = TextEditingController();
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountControllerProvider.notifier)
          .requestCode(_email.text, 'purchase_link');
      if (mounted) {
        unawaited(
          context.push(
            '/settings/code?email=${Uri.encodeComponent(_email.text.trim())}&purpose=purchase_link',
          ),
        );
      }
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
      title: l10n.unlockPurchase,
      busy: _busy,
      error: _error,
      onSubmit: _submit,
      submitLabel: l10n.paywallContinue,
      children: <Widget>[
        Text(l10n.unlockPurchaseBody),
        const SizedBox(height: 16),
        _Field(controller: _email, label: l10n.email, email: true),
      ],
    );
  }
}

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
      final EntryDestination destination = ref.read(entryDestinationProvider);
      if (destination == EntryDestination.profileChoice ||
          destination == EntryDestination.historyChoice ||
          destination == EntryDestination.retry) {
        context.go('/');
        return;
      }
      if (purpose != 'purchase_link') {
        context.go('/');
        return;
      }
      final AccountSession? session = ref
          .read(accountControllerProvider)
          .asData
          ?.value;
      final UnlockResultAction action = await showUnlockResultDialog(
        context,
        email: session?.email ?? email,
        premium: session?.premium ?? false,
      );
      if (!mounted) {
        return;
      }
      switch (action) {
        case UnlockResultAction.home:
          context.go('/');
        case UnlockResultAction.anotherEmail:
          await flow.leave();
          if (mounted) {
            context.go('/settings/unlock');
          }
        case UnlockResultAction.buy:
          context.go('/settings/paywall');
      }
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

enum UnlockResultAction { home, anotherEmail, buy }

Future<UnlockResultAction> showUnlockResultDialog(
  BuildContext context, {
  required String email,
  required bool premium,
}) async {
  final UnlockResultAction? action = await showDialog<UnlockResultAction>(
    context: context,
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;
      return AlertDialog(
        title: Text(
          premium ? l10n.premiumUnlockedTitle : l10n.premiumMissingTitle,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(email),
            const SizedBox(height: 12),
            Text(premium ? l10n.premiumUnlockedBody : l10n.premiumMissingBody),
          ],
        ),
        actions: <Widget>[
          if (premium)
            FilledButton(
              onPressed: () => Navigator.pop(context, UnlockResultAction.home),
              child: Text(l10n.paywallContinue),
            )
          else ...<Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, UnlockResultAction.buy),
              child: Text(l10n.premiumBuy),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, UnlockResultAction.anotherEmail),
              child: Text(l10n.premiumTryAnotherEmail),
            ),
          ],
        ],
      );
    },
  );
  return action ?? UnlockResultAction.home;
}

class AccountSection extends ConsumerStatefulWidget {
  const AccountSection({super.key});

  @override
  ConsumerState<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<AccountSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(accountControllerProvider.notifier).refresh());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<AccountSession?> account = ref.watch(
      accountControllerProvider,
    );
    final AccountSession? session = account.asData?.value;
    final EntryRecord record =
        ref.watch(entryRecordProvider).asData?.value ?? const EntryRecord();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (session == null) ...<Widget>[
          ListTile(
            title: Text(l10n.guestUsingTitle),
            subtitle: Text(l10n.guestUsingBody),
          ),
          ListTile(
            title: Text(l10n.signInToSync),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/welcome/email'),
          ),
        ] else ...<Widget>[
          ListTile(
            title: Text(l10n.email),
            subtitle: Text(session.email),
          ),
          ListTile(
            title: Text(l10n.syncSection),
            subtitle: Text(_syncLabel(l10n, record)),
          ),
          ListTile(
            title: Text(session.premium ? l10n.premiumOn : l10n.premiumOff),
          ),
          ListTile(
            title: Text(l10n.myPrograms),
            subtitle: Text(
              session.programs.isEmpty
                  ? l10n.noPrograms
                  : session.programs
                        .map((PurchasedProgram program) => program.name)
                        .join(', '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/account'),
          ),
          if (record.historyArchived)
            ListTile(
              title: Text(l10n.restoreHistory),
              subtitle: Text(l10n.restoreHistoryBody),
              onTap: () {
                unawaited(ref.read(entryFlowProvider).restoreHistory());
              },
            ),
          ListTile(
            title: Text(l10n.signOut),
            onTap: () {
              unawaited(ref.read(entryFlowProvider).leave());
            },
          ),
          ListTile(
            title: Text(l10n.deleteAccount),
            onTap: () {
              unawaited(
                _confirmDelete(
                  context,
                  ref,
                  hasPurchase: session.programs.isNotEmpty,
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

String _syncLabel(AppLocalizations l10n, EntryRecord record) {
  return switch (record.sync) {
    EntryRecord.syncSynced => l10n.syncSynced,
    EntryRecord.syncPending => l10n.syncPending,
    EntryRecord.syncFailed => l10n.syncFailed,
    _ => l10n.syncLocal,
  };
}

Future<void> _confirmDelete(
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
    this.error,
  });

  final String title;
  final List<Widget> children;
  final String submitLabel;
  final bool busy;
  final Future<void> Function()? onSubmit;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ...children,
          if (error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(error!, style: TextStyle(color: AppPalette.of(context).rest)),
          ],
          if (onSubmit != null) ...<Widget>[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: busy ? null : () => onSubmit!(),
              child: Text(submitLabel),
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
    this.secret = false,
    this.email = false,
    this.digits = false,
  });

  final TextEditingController controller;
  final String label;
  final bool secret;
  final bool email;
  final bool digits;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: secret,
        keyboardType: email
            ? TextInputType.emailAddress
            : digits
            ? TextInputType.number
            : TextInputType.text,
        autocorrect: !secret && !digits,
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
