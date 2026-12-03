import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../player_providers.dart';

/// The video. Click to play or pause, double-click for full screen.
class VideoSurface extends ConsumerWidget {
  const VideoSurface({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: ref.read(playbackProvider.notifier).playOrPause,
      onDoubleTap: ref.read(fullscreenProvider.notifier).toggle,
      child: Video(
        controller: ref.watch(videoControllerProvider),
        controls: NoVideoControls,
        // Let the frame behind show its theme colour around the picture.
        fill: const Color(0x00000000),
      ),
    );
  }
}
