import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/channel_logo.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/selectable_row.dart';
import '../../../shared/widgets/skeleton_list.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../home/presentation/widgets/channel_card.dart';
import '../../home/presentation/widgets/channel_grid_skeleton.dart';
import '../../player/presentation/widgets/now_playing_indicator.dart';
import 'library_providers.dart';

/// Favorites or Recently watched: channels from any country, as a list or
/// tiles.
class ChannelCollectionView extends ConsumerStatefulWidget {
  const ChannelCollectionView.favorites({super.key}) : favorites = true;
  const ChannelCollectionView.recent({super.key}) : favorites = false;

  final bool favorites;

  @override
  ConsumerState<ChannelCollectionView> createState() =>
      _ChannelCollectionViewState();
}

class _ChannelCollectionViewState extends ConsumerState<ChannelCollectionView> {
  final _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ids = widget.favorites
        ? ref.watch(favoritesProvider)
        : ref.watch(historyProvider);
    final channels = ref.watch(allChannelsProvider);
    final countries = {
      for (final c in ref.watch(countriesProvider).value ?? const []) c.code: c,
    };
    final tiles = ref.watch(collectionTilesProvider);
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    final offline = ref.watch(offlineChannelsProvider).value ?? const {};
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    void browse() => ref.read(currentViewProvider.notifier).show(AppView.home);

    // Channels that left the catalog stay saved and come back if they return.
    final shown = [
      for (final id in ids.value ?? const <String>[])
        if (channels.value?[id] case final channel?) channel,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.favorites ? 'Favorites' : 'Recently watched',
                    style: typography.title),
              ),
              if (shown.isNotEmpty)
                Tooltip(
                  message: tiles ? 'Show as list' : 'Show as tiles',
                  child: IconButton(
                    icon: Icon(
                        tiles
                            ? FluentIcons.view_list
                            : FluentIcons.grid_view_medium,
                        size: 16,
                        color: palette.muted),
                    onPressed: () =>
                        ref.read(collectionTilesProvider.notifier).toggle(),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ids.isLoading || channels.isLoading
                ? const SkeletonList()
                : shown.isEmpty
                    ? widget.favorites
                        ? EmptyState(
                            icon: FluentIcons.favorite_star,
                            title: 'No favorites yet',
                            message: 'Press the star while watching a '
                                'channel. Your favorites stay here, one '
                                'click away.',
                            actionLabel: 'Browse channels',
                            onAction: browse,
                          )
                        : EmptyState(
                            icon: FluentIcons.history,
                            title: 'Nothing watched yet',
                            message: 'The channels you watch show up here, '
                                'newest first, so you can jump back in.',
                            actionLabel: 'Browse channels',
                            onAction: browse,
                          )
                    : tiles
                        ? GridView.builder(
                            controller: _scroll,
                            // Room for the scrollbar and the cards' badges.
                            padding: const EdgeInsets.fromLTRB(12, 12, 16, 24),
                            gridDelegate: ChannelGridSkeleton.gridDelegate,
                            itemCount: shown.length,
                            itemBuilder: (context, i) {
                              final c = shown[i];
                              return ChannelCard(
                                channel: c,
                                offline: offline.containsKey(c.id),
                                favorite: favorites.contains(c.id),
                                onPressed: () => watchChannel(ref, c),
                              );
                            },
                          )
                        : ListView.builder(
                            controller: _scroll,
                            // Room for the scrollbar.
                            padding:
                                const EdgeInsets.only(right: 16, bottom: 24),
                            itemExtent: 56,
                            itemCount: shown.length,
                            itemBuilder: (context, i) {
                              final c = shown[i];
                              return SelectableRow(
                                leading:
                                    ChannelLogo(name: c.name, url: c.logoUrl),
                                title: c.name,
                                subtitle: countries[c.countryCode]?.name,
                                selected: false,
                                trailing: NowPlayingIndicator(channelId: c.id),
                                onPressed: () => watchChannel(ref, c),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
