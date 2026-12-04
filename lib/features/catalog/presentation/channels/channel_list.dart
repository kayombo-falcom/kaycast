import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/channel_logo.dart';
import '../../../../shared/widgets/message_view.dart';
import '../../../../shared/widgets/search_box.dart';
import '../../../../shared/widgets/selectable_row.dart';
import '../../../../shared/widgets/smooth_scroll_controller.dart';
import '../../../player/presentation/widgets/now_playing_indicator.dart';
import '../catalog_providers.dart';
import 'channel_list_header.dart';

/// Channels of the selected country, with search.
class ChannelList extends ConsumerStatefulWidget {
  const ChannelList({super.key});

  @override
  ConsumerState<ChannelList> createState() => _ChannelListState();
}

class _ChannelListState extends ConsumerState<ChannelList> {
  final _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final channels = ref.watch(channelsProvider);
    final selected = ref.watch(selectedChannelProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: ChannelListHeader(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SearchBox(
            placeholder: 'Search channels',
            onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
          ),
        ),
        Expanded(
          child: channels.when(
            data: (list) => list.isEmpty
                ? const MessageView('No channels found.')
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    itemExtent: 56,
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final c = list[i];
                      return SelectableRow(
                        leading: ChannelLogo(url: c.logoUrl, name: c.name),
                        title: c.name,
                        subtitle: c.categories.isEmpty
                            ? null
                            : c.categories.join(', '),
                        selected: selected?.id == c.id,
                        trailing: NowPlayingIndicator(channelId: c.id),
                        onPressed: () => ref
                            .read(selectedChannelProvider.notifier)
                            .select(c),
                      );
                    },
                  ),
            loading: () => const MessageView.loading('Loading channels...'),
            error: (e, _) => MessageView.error(
              e.toString(),
              onRetry: () => ref.invalidate(channelsProvider),
            ),
          ),
        ),
      ],
    );
  }
}
