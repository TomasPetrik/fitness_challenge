import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

const double _doneBarHeight = 48;

/// Hides the software keyboard.
///
/// The iOS number pad has no key that dismisses it. Unfocusing the field
/// closes a live connection. [TextInput.hide] also covers a pad that stayed
/// up after its field left the tree.
void dismissKeyboard() {
  final FocusNode? focus = FocusManager.instance.primaryFocus;
  if (focus != null && focus is! FocusScopeNode && focus.hasFocus) {
    focus.unfocus();
  }
  unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.hide'));
}

/// Closes the keyboard on a tap outside a field. On iOS it also draws a Done
/// bar above the keyboard, because the number pad used for set reps has no
/// dismiss key and otherwise stays on the next screen.
class KeyboardDismiss extends StatelessWidget {
  const KeyboardDismiss({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final double keyboard = media.viewInsets.bottom;
    final bool ios = Theme.of(context).platform == TargetPlatform.iOS;
    final bool showBar = ios && keyboard > 0;
    return MediaQuery(
      data: media.copyWith(
        viewInsets: media.viewInsets.copyWith(
          bottom: keyboard + (showBar ? _doneBarHeight : 0),
        ),
      ),
      child: Stack(
        children: <Widget>[
          Listener(
            behavior: HitTestBehavior.translucent,
            onPointerUp: (PointerUpEvent event) {
              _dismissOnOutsideTap(context, event);
            },
            child: child,
          ),
          if (showBar)
            Positioned(
              left: 0,
              right: 0,
              bottom: keyboard,
              height: _doneBarHeight,
              child: const _DoneBar(),
            ),
        ],
      ),
    );
  }
}

void _dismissOnOutsideTap(BuildContext context, PointerUpEvent event) {
  final FocusNode? focus = FocusManager.instance.primaryFocus;
  final bool typing = focus != null && focus is! FocusScopeNode;
  final bool open = MediaQuery.viewInsetsOf(context).bottom > 0;
  if (!typing && !open) {
    return;
  }
  final HitTestResult hit = HitTestResult();
  WidgetsBinding.instance.hitTestInView(hit, event.position, event.viewId);
  if (_keepsKeyboard(hit, focus)) {
    return;
  }
  dismissKeyboard();
}

/// A tap on the focused field, or on another text field, keeps the keyboard.
bool _keepsKeyboard(HitTestResult hit, FocusNode? focus) {
  final RenderObject? field = focus is FocusScopeNode
      ? null
      : focus?.context?.findRenderObject();
  for (final HitTestEntry entry in hit.path) {
    final HitTestTarget target = entry.target;
    if (target is RenderEditable) {
      return true;
    }
    if (field != null && target is RenderObject && _under(target, field)) {
      return true;
    }
  }
  return false;
}

bool _under(RenderObject node, RenderObject ancestor) {
  RenderObject? current = node;
  while (current != null) {
    if (identical(current, ancestor)) {
      return true;
    }
    current = current.parent;
  }
  return false;
}

class _DoneBar extends StatelessWidget {
  const _DoneBar();

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceHigh,
        border: Border(top: BorderSide(color: palette.outlineVariant)),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          onPressed: dismissKeyboard,
          style: TextButton.styleFrom(
            foregroundColor: palette.amber,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            minimumSize: const Size(0, _doneBarHeight),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            context.l10n.keyboardDone.toUpperCase(),
            style: const TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}
