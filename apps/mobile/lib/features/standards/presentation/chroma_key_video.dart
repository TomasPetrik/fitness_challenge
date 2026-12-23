import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Plays [asset] through video_player and keys out [keyColor].
///
/// [tolerance] is the RGB distance, from 0 to about 1.7, at which a pixel
/// still counts as the plate. [intensity] is how fully that plate is removed,
/// from 0 to 1.
class ChromaKeyVideo extends StatefulWidget {
  const ChromaKeyVideo({
    this.asset = 'assets/exercises/pullup.mp4',
    this.keyColor = pullupGreen,
    this.tolerance = pullupTolerance,
    this.intensity = 1,
    super.key,
  });

  /// Green plate on the pull-up clip, rgb(8, 248, 6).
  static const Color pullupGreen = Color.fromARGB(255, 8, 248, 6);

  /// The flat plate sits within about 0.03 of [pullupGreen]. Its noisy edge
  /// reaches about 0.30, still short of the athlete.
  static const double pullupTolerance = 0.32;

  /// Width over height of the exercise clips. Both frames are 9:16.
  static const double frameAspect = 9 / 16;

  final String asset;
  final Color keyColor;
  final double tolerance;
  final double intensity;

  @override
  State<ChromaKeyVideo> createState() => _ChromaKeyVideoState();
}

class _ChromaKeyVideoState extends State<ChromaKeyVideo>
    with WidgetsBindingObserver {
  static Future<FragmentProgram>? _programLoad;

  VideoPlayerController? _controller;
  FragmentShader? _shader;
  var _closed = false;
  DateTime? _lastRepaint;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_ensurePlaying());
    }
  }

  Future<FragmentProgram> _program() {
    return _programLoad ??= FragmentProgram.fromAsset(
      'shaders/chroma_key.frag',
    );
  }

  Future<void> _start() async {
    final VideoPlayerController controller = VideoPlayerController.asset(
      widget.asset,
      videoPlayerOptions: VideoPlayerOptions(
        preventsDisplaySleepDuringVideoPlayback: false,
      ),
    );
    try {
      final FragmentProgram program = await _program();
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();
      if (!mounted || _closed) {
        await controller.dispose();
        return;
      }
      controller.addListener(_onFrame);
      setState(() {
        _controller = controller;
        _shader = program.fragmentShader();
      });
    } on Object {
      await controller.dispose();
    }
  }

  Future<void> _ensurePlaying() async {
    final VideoPlayerController? controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }
    if (!controller.value.isPlaying) {
      await controller.play();
    }
  }

  void _onFrame() {
    if (!mounted) {
      return;
    }
    final VideoPlayerController? controller = _controller;
    if (controller != null &&
        controller.value.isInitialized &&
        !controller.value.isPlaying) {
      unawaited(_ensurePlaying());
    }
    // The controller notifies every video frame. A full rebuild runs the
    // chroma shader; ~30 fps is enough for smooth motion without stalling UI.
    final DateTime now = DateTime.now();
    if (_lastRepaint != null &&
        now.difference(_lastRepaint!) < const Duration(milliseconds: 33)) {
      return;
    }
    _lastRepaint = now;
    setState(() {});
  }

  @override
  void dispose() {
    _closed = true;
    WidgetsBinding.instance.removeObserver(this);
    final VideoPlayerController? controller = _controller;
    controller?.removeListener(_onFrame);
    if (controller != null) {
      unawaited(controller.dispose());
    }
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VideoPlayerController? controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    final Widget player = VideoPlayer(controller);
    return FittedBox(
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: _keyed(player),
      ),
    );
  }

  Widget _keyed(Widget player) {
    final FragmentShader? shader = _shader;
    if (shader == null || !ImageFilter.isShaderFilterSupported) {
      return player;
    }
    final Color key = widget.keyColor;
    shader
      ..setFloat(2, key.r)
      ..setFloat(3, key.g)
      ..setFloat(4, key.b)
      ..setFloat(5, widget.tolerance)
      ..setFloat(6, widget.intensity);
    return ImageFiltered(
      imageFilter: ImageFilter.shader(shader),
      child: player,
    );
  }
}
