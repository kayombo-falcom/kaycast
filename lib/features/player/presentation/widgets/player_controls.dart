import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../player_providers.dart';
import 'fullscreen_button.dart';
import 'play_pause_button.dart';
import 'volume_control.dart';

/// Floating control bar over the video. Always drawn in the dark theme,
/// because it sits on video in both light and dark mode.
class PlayerControls extends ConsumerWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playbackProvider);
    final status = playback.status;

    return FluentTheme(
      data: AppTheme.dark,
      child: Builder(builder: (context) {
        final typography = FluentTheme.of(context).typography;
        return Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xCC000000),
            borderRadius: BorderRadius.circular(AppRadius.control),
            border: Border.all(color: AppPalette.dark.border),
          ),
          child: Row(
            children: [
              const PlayPauseButton(),
              const SizedBox(width: 4),
              const VolumeControl(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playback.channel?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.bodyStrong,
                    ),
                    if (status != null)
                      Text(
                        status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typography.caption
                            ?.copyWith(color: AppColors.accent),
                      ),
                  ],
                ),
              ),
              const FullscreenButton(),
            ],
          ),
        );
      }),
    );
  }
}
