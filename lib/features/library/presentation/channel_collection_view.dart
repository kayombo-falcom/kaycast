import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../shared/widgets/channel_logo.dart';
import '../../../shared/widgets/message_view.dart';
import '../../../shared/widgets/selectable_row.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../catalog/presentation/catalog_providers.dart';
import 'library_providers.dart';

/// Favorites or Recently watched: a list of channels from any country.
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
    final typography = FluentTheme.of(context).typography;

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
          Text(widget.favorites ? 'Favorites' : 'Recently watched',
              style: typography.title),
          const SizedBox(height: 16),
          Expanded(
            child: ids.isLoading || channels.isLoading
                ? const MessageView.loading('Loading...')
                : shown.isEmpty
                    ? MessageView(widget.favorites
                        ? 'No favorites yet. Use the star while watching a '
                            'channel to add it here.'
                        : 'Channels you watch will appear here.')
                    : ListView.builder(
                        controller: _scroll,
                        itemExtent: 56,
                        itemCount: shown.length,
                        itemBuilder: (context, i) {
                          final c = shown[i];
                          return SelectableRow(
                            leading: ChannelLogo(name: c.name, url: c.logoUrl),
                            title: c.name,
                            subtitle: countries[c.countryCode]?.name,
                            selected: false,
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
