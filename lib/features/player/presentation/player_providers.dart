import 'package:flutter/widgets.dart';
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

final videoControllerProvider = Provider<VideoController>((ref) {
  final controller = VideoController(ref.watch(playerProvider));
  // Windows can stop updating the picture while the app is minimized or
  // in the background, and the sound plays on. Rebuild it on return.
  final lifecycle =
      AppLifecycleListener(onResume: () => rebuildVideoOutput(controller));
  ref.onDispose(lifecycle.dispose);
  return controller;
});

/// Unfreezes the picture after window changes. Setting the output size and
/// then back to automatic makes the video library create a fresh output.
Future<void> rebuildVideoOutput(VideoController controller) async {
  final width = controller.player.state.width;
  final height = controller.player.state.height;
  if (width == null || height == null) return;
  await controller.setSize(width: width, height: height);
  await controller.setSize();
}

/// What is playing, with stream fallback and volume actions.
final playbackProvider =
    NotifierProvider<PlaybackController, PlaybackState>(PlaybackController.new);

/// Whether the window is in full screen.
final fullscreenProvider =
    NotifierProvider<FullscreenController, bool>(FullscreenController.new);
