import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../player_providers.dart';

class PlayPauseButton extends ConsumerWidget {
  const PlayPauseButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    return StreamBuilder<bool>(
      stream: player.stream.playing,
      initialData: player.state.playing,
      builder: (context, snap) {
        final playing = snap.data ?? false;
        return Tooltip(
          message: playing ? 'Pause (Space)' : 'Play (Space)',
          child: IconButton(
            icon: Icon(playing ? WindowsIcons.pause : WindowsIcons.play,
                size: 18),
            onPressed: ref.read(playbackProvider.notifier).playOrPause,
          ),
        );
      },
    );
  }
}
