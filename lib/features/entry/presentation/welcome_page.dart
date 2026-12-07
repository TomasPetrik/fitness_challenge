import 'dart:async';
import 'dart:ui';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

/// Grayscale at 125% contrast, the grade on the Stitch welcome still.
const ColorFilter _welcomeGrade = ColorFilter.matrix(<double>[
  0.26575,
  0.894,
  0.09025,
  0,
  -32,
  0.26575,
  0.894,
  0.09025,
  0,
  -32,
  0.26575,
  0.894,
  0.09025,
  0,
  -32,
  0,
  0,
  0,
  1,
  0,
]);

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
    final ButtonStyle actionStyle = _welcomeActionStyle(text);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: const Color(0x00000000),
        systemNavigationBarColor: AppColors.canvas,
      ),
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (video != null && video.value.isInitialized)
              ColorFiltered(
                colorFilter: _welcomeGrade,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: video.value.size.width,
                    height: video.value.size.height,
                    child: VideoPlayer(video),
                  ),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0xE60A0E17),
                    Color(0x330A0E17),
                    Color(0xF20A0E17),
                  ],
                ),
              ),
            ),
            SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 48, 16, 32),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        l10n.welcomeTitle.toUpperCase(),
                        style: text.displaySmall?.copyWith(
                          color: AppColors.onSurface,
                          height: 36 / 32,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.welcomeBody,
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      FilledButton(
                        key: WelcomePage.emailKey,
                        style: actionStyle,
                        onPressed: () => context.push('/welcome/email'),
                        child: Text(l10n.continueWithEmail),
                      ),
                      const SizedBox(height: 8),
                      _GuestContinueButton(
                        label: l10n.continueWithoutAccount,
                        onPressed: () {
                          unawaited(ref.read(entryFlowProvider).chooseGuest());
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.guestDataWarning,
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

ButtonStyle _welcomeActionStyle(TextTheme text) {
  return FilledButton.styleFrom(
    backgroundColor: AppColors.amber,
    foregroundColor: AppColors.onAmber,
    minimumSize: const Size.fromHeight(56),
    textStyle: text.labelLarge,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
  );
}

class _GuestContinueButton extends StatelessWidget {
  const _GuestContinueButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: OutlinedButton(
          key: WelcomePage.guestKey,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.onSurface,
            backgroundColor: AppColors.canvas.withValues(alpha: 0.7),
            minimumSize: const Size.fromHeight(56),
            side: BorderSide(color: AppColors.onSurface.withValues(alpha: 0.4)),
            textStyle: text.labelLarge,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ),
          onPressed: onPressed,
          child: Text(label),
        ),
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
            Text(_error!, style: TextStyle(color: AppPalette.of(context).rest)),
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
