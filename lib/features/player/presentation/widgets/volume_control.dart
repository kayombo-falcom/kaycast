import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../player_providers.dart';

/// Mute button and volume slider.
class VolumeControl extends ConsumerWidget {
  const VolumeControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    final playback = ref.read(playbackProvider.notifier);
    return StreamBuilder<double>(
      stream: player.stream.volume,
      initialData: player.state.volume,
      builder: (context, snap) {
        final volume = snap.data ?? 100;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: volume == 0 ? 'Unmute (M)' : 'Mute (M)',
              child: IconButton(
                icon: Icon(
                  volume == 0
                      ? WindowsIcons.volume0
                      : volume < 50
                          ? WindowsIcons.volume2
                          : WindowsIcons.volume3,
                  size: 16,
                ),
                onPressed: playback.toggleMute,
              ),
            ),
            SizedBox(
              width: 110,
              child: Slider(
                value: volume.clamp(0, 100),
                max: 100,
                label: '${volume.round()}',
                onChanged: playback.setVolume,
              ),
            ),
          ],
        );
      },
    );
  }
}
