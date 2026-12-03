import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'fullscreen_controller.dart';
import 'playback_controller.dart';

/// The one video player of the app.
final playerProvider = Provider<Player>((ref) {
  final player = Player();
  ref.onDispose(player.dispose);
  return player;
});

final videoControllerProvider = Provider<VideoController>(
  (ref) => VideoController(ref.watch(playerProvider)),
);

/// What is playing, with stream fallback and volume actions.
final playbackProvider =
    NotifierProvider<PlaybackController, PlaybackState>(PlaybackController.new);

/// Whether the window is in full screen.
final fullscreenProvider =
    NotifierProvider<FullscreenController, bool>(FullscreenController.new);
