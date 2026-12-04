import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../../core/network/connection.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/filter_chip.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../home/presentation/widgets/channel_card.dart';
import '../../home/presentation/widgets/channel_grid_skeleton.dart';
import '../domain/live_station.dart';
import 'live_providers.dart';

/// YouTube Live: TV stations' official live streams on YouTube, kept apart
/// from the catalogue's channels. Live now first, then what starts soon,
/// then the stations that are off air.
class LiveView extends ConsumerStatefulWidget {
  const LiveView({super.key});

  @override
  ConsumerState<LiveView> createState() => _LiveViewState();
}

class _LiveViewState extends ConsumerState<LiveView> {
  final _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final list = ref.watch(liveListProvider);
    final filter = ref.watch(liveCountryProvider);
    final countryNames = {
      for (final c in ref.watch(countriesProvider).value ?? const [])
        c.code: c.name,
    };
    String placeName(String? code) => code == null || code == LiveCountry.world
        ? 'World'
        : countryNames[code] ?? code;

    final updated = list.value?.updated.toLocal();
    final header = SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      sliver: SliverList.list(children: [
        Text('YouTube Live', style: typography.title),
        const SizedBox(height: 4),
        Text(
          'Official live streams from TV stations on YouTube.'
          '${updated == null ? '' : ' Updated at ${_time(updated)}.'}',
          style: typography.body?.copyWith(color: palette.muted),
        ),
      ]),
    );

    return list.when(
      loading: () => CustomScrollView(slivers: [
        header,
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 24),
            child: SizedBox(height: 420, child: ChannelGridSkeleton()),
          ),
        ),
      ]),
      error: (_, __) {
        final online = ref.watch(connectionProvider);
        return CustomScrollView(slivers: [
          header,
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon:
                  online ? WindowsIcons.warning : WindowsIcons.network_offline,
              title: online
                  ? "Can't load YouTube Live right now"
                  : "You're offline",
              message: online
                  ? 'Your other channels still work. Try again in a moment.'
                  : 'YouTube Live will come back when your connection does.',
              actionLabel: 'Try again',
              onAction: () => ref.invalidate(liveListProvider),
            ),
          ),
        ]);
      },
      data: (list) {
        final places = <String>{
          for (final s in list.stations) s.countryCode ?? LiveCountry.world,
        };
        final shown = list.stations
            .where((s) =>
                filter == null ||
                (s.countryCode ?? LiveCountry.world) == filter)
            .toList();
        final live = shown.where((s) => s.status == LiveStatus.live).toList();
        final upcoming = shown
            .where((s) => s.status == LiveStatus.upcoming)
            .toList()
          ..sort((a, b) => (a.startsAt ?? DateTime(9999))
              .compareTo(b.startsAt ?? DateTime(9999)));
        final offAir =
            shown.where((s) => s.status == LiveStatus.offline).toList();

        Widget grid(List<LiveStation> stations) => SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              sliver: SliverGrid.builder(
                gridDelegate: ChannelGridSkeleton.gridDelegate,
                itemCount: stations.length,
                itemBuilder: (context, i) {
                  final channel = stations[i].toChannel();
                  return ChannelCard(
                    channel: channel,
                    offline: !stations[i].isLive,
                    favorite: false,
                    caption: liveCaption(stations[i]),
                    previewUrl: stations[i].previewUrl,
                    onPressed: () => watchChannel(ref, channel),
                  );
                },
              ),
            );

        return CustomScrollView(
          controller: _scroll,
          slivers: [
            header,
            if (places.length > 1)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: FilterChipRow(children: [
                    for (final place in [null, ...places])
                      FilterChip(
                        label: place == null ? 'All' : placeName(place),
                        selected: filter == place,
                        onPressed: () => ref
                            .read(liveCountryProvider.notifier)
                            .select(place),
                      ),
                  ]),
                ),
              ),
            SliverToBoxAdapter(
              child: SectionTitle('Live now',
                  count: live.isEmpty ? null : '${live.length} live'),
            ),
            if (live.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                sliver: SliverToBoxAdapter(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        filter == null
                            ? 'Nothing is live right now.'
                            : 'Nothing live in ${placeName(filter)} right now.',
                        style: typography.body?.copyWith(color: palette.muted),
                      ),
                      if (filter != null)
                        HyperlinkButton(
                          onPressed: () => ref
                              .read(liveCountryProvider.notifier)
                              .select(null),
                          child: const Text('Show all'),
                        ),
                    ],
                  ),
                ),
              )
            else
              grid(live),
            if (upcoming.isNotEmpty) ...[
              const SliverToBoxAdapter(child: SectionTitle('Starting soon')),
              grid(upcoming),
            ],
            if (offAir.isNotEmpty) ...[
              const SliverToBoxAdapter(
                  child: SectionTitle('Not live right now')),
              grid(offAir),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    );
  }

  static String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
