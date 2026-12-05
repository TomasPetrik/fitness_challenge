import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  static const Key emailKey = Key('continue-with-email');
  static const Key guestKey = Key('continue-without-account');

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  VideoPlayerController? _video;
  var _closed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_startVideo());
  }

  Future<void> _startVideo() async {
    final VideoPlayerController controller = VideoPlayerController.asset(
      'assets/welcome/intro.mp4',
    );
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();
    } on Object {
      await controller.dispose();
      return;
    }
    if (!mounted || _closed) {
      await controller.dispose();
      return;
    }
    setState(() => _video = controller);
  }

  @override
  void dispose() {
    _closed = true;
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme text = Theme.of(context).textTheme;
    final VideoPlayerController? video = _video;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (video != null && video.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: video.value.size.width,
                height: video.value.size.height,
                child: VideoPlayer(video),
              ),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0x8C000000),
                  Color(0x00000000),
                  Color(0x00000000),
                  Color(0xE6000000),
                ],
                stops: <double>[0, 0.28, 0.48, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.welcomeTitle,
                    style: text.headlineMedium?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.welcomeBody,
                    style: text.bodyLarge?.copyWith(color: Colors.white),
                  ),
                  const Spacer(),
                  FilledButton(
                    key: WelcomePage.emailKey,
                    onPressed: () => context.push('/welcome/email'),
                    child: Text(l10n.continueWithEmail),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    key: WelcomePage.guestKey,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: const Color(0x66000000),
                      side: const BorderSide(color: Colors.white),
                    ),
                    onPressed: () {
                      unawaited(ref.read(entryFlowProvider).chooseGuest());
                    },
                    child: Text(l10n.continueWithoutAccount),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.guestDataWarning,
                    style: text.bodyMedium?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmailContinuePage extends ConsumerStatefulWidget {
  const EmailContinuePage({super.key});

  @override
  ConsumerState<EmailContinuePage> createState() => _EmailContinuePageState();
}

class _EmailContinuePageState extends ConsumerState<EmailContinuePage> {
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
          .requestCode(_email.text, 'login');
      if (mounted) {
        await context.push(
          '/welcome/code?email=${Uri.encodeComponent(_email.text.trim())}',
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.continueWithEmail)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: <Widget>[
          Text(l10n.emailContinueBody),
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.email),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: AppPalette.of(context).rest),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(l10n.paywallContinue),
          ),
        ],
      ),
    );
  }
}
