import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// One gesture of a tutorial, shown again and again until the next one.
@immutable
class GestureLesson {
  const GestureLesson({
    required this.caption,
    required this.duration,
    required this.build,
  });

  final String caption;

  /// Of one round. It ends as it began, so it can repeat without a jump.
  final Duration duration;

  /// A copy of the taught elements with a [TutorialFinger] at a moment of the
  /// round, from 0 to 1, as wide as the original. The moment 0.3 is the still
  /// picture shown when animations are off.
  final Widget Function(BuildContext context, double time, double width) build;
}

/// Plays [lessons] one after another over the dimmed screen. What they build
/// is laid over the original at [link], so the original stays as is.
Future<void> showGestureTutorial(
  BuildContext context, {
  required LayerLink link,
  required List<GestureLesson> lessons,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.78),
    transitionDuration: const Duration(milliseconds: 250),
    transitionBuilder: (_, Animation<double> animation, _, Widget child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (_, _, _) => _GestureTutorial(link: link, lessons: lessons),
  );
}

/// How far the finger is down at [time] of a round, when it touches the screen
/// between [from] and [to].
double tutorialPress(double time, double from, double to) =>
    tutorialProgress(time, from - 0.04, from) -
    tutorialProgress(time, to, to + 0.04);

/// Eased way from 0 to 1 between [from] and [to] of a round.
double tutorialProgress(double time, double from, double to) =>
    Curves.easeInOut.transform(((time - from) / (to - from)).clamp(0.0, 1.0));

class _GestureTutorial extends StatefulWidget {
  const _GestureTutorial({required this.link, required this.lessons});

  final LayerLink link;
  final List<GestureLesson> lessons;

  @override
  State<_GestureTutorial> createState() => _GestureTutorialState();
}

class _GestureTutorialState extends State<_GestureTutorial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _round = AnimationController(vsync: this);
  var _index = 0;

  GestureLesson get _lesson => widget.lessons[_index];
  bool get _isLast => _index == widget.lessons.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _play();
  }

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  void _play() {
    if (MediaQuery.disableAnimationsOf(context)) {
      // A still picture in the middle of the gesture.
      _round.value = 0.3;
      return;
    }
    _round
      ..duration = _lesson.duration
      ..value = 0;
    unawaited(_round.repeat());
  }

  void _next() {
    if (_isLast) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _index++);
    _play();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    const inset = 8.0;
    final double width = widget.link.leaderSize?.width ?? 0;
    return Stack(
      children: <Widget>[
        Positioned(
          left: 0,
          top: 0,
          child: CompositedTransformFollower(
            link: widget.link,
            showWhenUnlinked: false,
            offset: const Offset(-inset, -inset),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Material(
                  color: palette.canvas,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(inset),
                    child: SizedBox(
                      width: width,
                      child: AnimatedBuilder(
                        animation: _round,
                        builder: (BuildContext context, _) =>
                            _lesson.build(context, _round.value, width),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: _LessonCard(
              caption: _lesson.caption,
              index: _index,
              count: widget.lessons.length,
              onNext: _next,
              onSkip: _isLast ? null : () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ],
    );
  }
}

/// The hand which shows a gesture.
class TutorialFinger extends StatelessWidget {
  const TutorialFinger({required this.press, super.key});

  /// From 0 above the screen to 1 on it.
  final double press;

  static const double _size = 52;

  /// Where the icon points.
  static const Offset tip = Offset(_size * 10 / 24, _size * 3 / 24);

  @override
  Widget build(BuildContext context) {
    const touch = 40.0;
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: tip.dx - touch / 2,
            top: tip.dy - touch / 2,
            child: Transform.scale(
              scale: 0.4 + 0.6 * press,
              child: Container(
                width: touch,
                height: touch,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.45 * press),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.35 * press),
                  ),
                ),
              ),
            ),
          ),
          Transform.scale(
            scale: 1.12 - 0.12 * press,
            origin: tip - const Offset(_size / 2, _size / 2),
            child: const Icon(
              Icons.pan_tool_alt,
              size: _size,
              color: Colors.white,
              shadows: <Shadow>[
                Shadow(blurRadius: 3),
                Shadow(blurRadius: 10, color: Colors.black54),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.caption,
    required this.index,
    required this.count,
    required this.onNext,
    required this.onSkip,
  });

  final String caption;
  final int index;
  final int count;
  final VoidCallback onNext;

  /// Null on the last lesson, where nothing is left to skip.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: onSkip == null
                        ? null
                        : TextButton(
                            onPressed: onSkip,
                            child: _ButtonLabel(l10n.programTutorialSkip),
                          ),
                  ),
                ),
                for (var dot = 0; dot < count; dot++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: dot == index
                          ? palette.gold
                          : palette.outlineVariant,
                    ),
                  ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: onNext,
                      child: _ButtonLabel(
                        onSkip == null
                            ? l10n.programTutorialDone
                            : l10n.programTutorialNext,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One line also with large text on a narrow phone.
class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1));
  }
}
