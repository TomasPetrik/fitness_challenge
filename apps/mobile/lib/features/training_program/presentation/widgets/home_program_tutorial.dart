import 'package:fitness_challenge/app/widgets/gesture_tutorial.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/home_program_section.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Shows the new owner of the program what to tap on Home: first the text of
/// the program, then the plan. The card shown is a copy laid over the one at
/// [link].
Future<void> showHomeProgramTutorial(
  BuildContext context, {
  required LayerLink link,
}) {
  final AppLocalizations l10n = context.l10n;
  final readLink = LayerLink();
  final createLink = LayerLink();
  GestureLesson tap(String caption, LayerLink taught) => GestureLesson(
    caption: caption,
    duration: const Duration(milliseconds: 2400),
    build: (_, double time, _) => _TapScene(
      readLink: readLink,
      createLink: createLink,
      taught: taught,
      press: tutorialPress(time, 0.28, 0.42),
    ),
  );
  return showGestureTutorial(
    context,
    link: link,
    lessons: <GestureLesson>[
      tap(l10n.homeTutorialRead, readLink),
      tap(l10n.homeTutorialCreate, createLink),
    ],
  );
}

/// The card with the finger over the button at [taught].
class _TapScene extends StatelessWidget {
  const _TapScene({
    required this.readLink,
    required this.createLink,
    required this.taught,
    required this.press,
  });

  final LayerLink readLink;
  final LayerLink createLink;
  final LayerLink taught;
  final double press;

  /// At the end of the button, so the hand does not cover its label.
  static const Alignment _spot = Alignment(0.8, 0);

  TransitionBuilder _button(LayerLink link) =>
      (_, Widget? child) => CompositedTransformTarget(
        link: link,
        child: AnimatedOpacity(
          opacity: link == taught ? 1 : 0.25,
          duration: const Duration(milliseconds: 250),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        CreatePlanCard(
          onCreate: () {},
          onRead: () {},
          wrapCreate: _button(createLink),
          wrapRead: _button(readLink),
        ),
        Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: taught,
            showWhenUnlinked: false,
            targetAnchor: _spot,
            offset: Offset(0, 14 * (1 - press)) - TutorialFinger.tip,
            child: TutorialFinger(press: press),
          ),
        ),
      ],
    );
  }
}
