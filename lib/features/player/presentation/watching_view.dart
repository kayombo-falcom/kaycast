import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../catalog/presentation/channels/channel_list.dart';
import '../../library/presentation/library_providers.dart';
import '../../youtube_live/presentation/widgets/live_station_list.dart';
import 'player_providers.dart';
import 'player_view.dart';

/// The player with the country's channel list beside it; for a YouTube
/// station, the YouTube Live stations instead. Full screen shows only the
/// player.
class WatchingView extends ConsumerWidget {
  const WatchingView({super.key});

  /// Below this window width the side channel list is hidden.
  static const double _listMinWindowWidth = 1000;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(fullscreenProvider)) return const PlayerView();

    final channel = ref.watch(playbackProvider).channel;
    final youtube = channel?.isYouTube ?? false;
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final favorite = channel != null &&
        (ref.watch(favoritesProvider).value ?? const []).contains(channel.id);
    final countryName = ref
        .watch(countriesProvider)
        .value
        ?.where((c) => c.code == channel?.countryCode)
        .firstOrNull
        ?.name;
    final subtitle =
        youtube ? 'YouTube Live · ${countryName ?? 'World'}' : countryName;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Tooltip(
                      message: 'Back',
                      child: IconButton(
                        icon: const Icon(WindowsIcons.back, size: 16),
                        onPressed: ref.read(currentViewProvider.notifier).back,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(channel?.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: typography.subtitle),
                          if (subtitle != null)
                            Text(subtitle,
                                style: typography.caption
                                    ?.copyWith(color: palette.muted)),
                        ],
                      ),
                    ),
                    // Favorites hold catalogue channels; YouTube stations
                    // come and go with the live list.
                    if (channel != null && !youtube)
                      Tooltip(
                        message: favorite
                            ? 'Remove from favorites'
                            : 'Add to favorites',
                        child: IconButton(
                          icon: Icon(
                            favorite
                                ? WindowsIcons.favorite_star_fill
                                : WindowsIcons.favorite_star,
                            size: 18,
                            color: favorite ? palette.highlight : palette.muted,
                          ),
                          onPressed: () => ref
                              .read(favoritesProvider.notifier)
                              .toggle(channel.id),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Expanded(child: PlayerView()),
              ],
            ),
          ),
        ),
        if (MediaQuery.sizeOf(context).width >= _listMinWindowWidth) ...[
          Container(width: 1, color: palette.border),
          SizedBox(
            width: 320,
            child: youtube ? const LiveStationList() : const ChannelList(),
          ),
        ],
      ],
    );
  }
}
