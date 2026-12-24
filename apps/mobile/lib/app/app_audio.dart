import 'package:audioplayers/audioplayers.dart';
import 'package:video_player/video_player.dart';

/// Silent looping clips. Mix so Spotify keeps playing when the app returns.
final VideoPlayerOptions decorativeVideoOptions = VideoPlayerOptions(
  mixWithOthers: true,
  preventsDisplaySleepDuringVideoPlayback: false,
);

/// Lets other apps keep playing while Petrik Fitness is open.
Future<void> allowMixedAppAudio() async {
  try {
    await AudioPlayer.global.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
  } on Object {
    // Tests and platforms without the plugin skip this session.
  }
}
