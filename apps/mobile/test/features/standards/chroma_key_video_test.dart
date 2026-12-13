import 'dart:ui';

import 'package:fitness_challenge/features/standards/presentation/chroma_key_video.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('chroma key shader accepts the pull-up plate', () async {
    final FragmentProgram program = await FragmentProgram.fromAsset(
      'shaders/chroma_key.frag',
    );
    final FragmentShader shader = program.fragmentShader()
      ..setFloat(2, ChromaKeyVideo.pullupGreen.r)
      ..setFloat(3, ChromaKeyVideo.pullupGreen.g)
      ..setFloat(4, ChromaKeyVideo.pullupGreen.b)
      ..setFloat(5, ChromaKeyVideo.pullupTolerance)
      ..setFloat(6, 1);
    if (ImageFilter.isShaderFilterSupported) {
      ImageFilter.shader(shader);
    }
    shader.dispose();
  });
}
