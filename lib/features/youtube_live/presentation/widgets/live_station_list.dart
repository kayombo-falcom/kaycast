import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/channel_logo.dart';
import '../../../../shared/widgets/selectable_row.dart';
import '../../../../shared/widgets/smooth_scroll_controller.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../../../player/presentation/widgets/now_playing_indicator.dart';
import '../../domain/live_station.dart';
import '../live_providers.dart';

/// YouTube Live stations beside the player, live ones first, so switching
/// stays among YouTube stations.
class LiveStationList extends ConsumerStatefulWidget {
  const LiveStationList({super.key});

  @override
  ConsumerState<LiveStationList> createState() => _LiveStationListState();
}

class _LiveStationListState extends ConsumerState<LiveStationList> {
  final _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final selected = ref.watch(selectedChannelProvider);
    final stations = [
      ...?ref.watch(liveListProvider).value?.stations,
    ]..sort((a, b) => (a.isLive ? 0 : 1).compareTo(b.isLive ? 0 : 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text('YouTube Live', style: typography.subtitle),
        ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            itemExtent: 56,
            itemCount: stations.length,
            itemBuilder: (context, i) {
              final channel = stations[i].toChannel();
              return Opacity(
                opacity: stations[i].status == LiveStatus.live ? 1 : 0.55,
                child: SelectableRow(
                  leading:
                      ChannelLogo(url: channel.logoUrl, name: channel.name),
                  title: channel.name,
                  subtitle: liveCaption(stations[i]),
                  selected: selected?.id == channel.id,
                  trailing: NowPlayingIndicator(channelId: channel.id),
                  onPressed: () => ref
                      .read(selectedChannelProvider.notifier)
                      .select(channel),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
