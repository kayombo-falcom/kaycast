import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/channel_logo.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/filter_chip.dart';
import '../../../shared/widgets/message_view.dart';
import '../../../shared/widgets/search_box.dart';
import '../../../shared/widgets/selectable_row.dart';
import '../../../shared/widgets/skeleton_list.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../catalog/presentation/sidebar/country_code_badge.dart';
import '../../player/presentation/widgets/now_playing_indicator.dart';
import '../../youtube_live/domain/live_station.dart';
import '../../youtube_live/presentation/live_providers.dart';
import 'search_providers.dart';

/// Search one country or all countries; results grouped by country.
class SearchView extends ConsumerStatefulWidget {
  const SearchView({super.key});

  @override
  ConsumerState<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends ConsumerState<SearchView> {
  /// Countries shown before "Show more countries".
  static const int _firstGroups = 6;

  /// Channels shown per country; the rest are one click away.
  static const int _perGroup = 10;

  final _scroll = SmoothScrollController();
  late final _text =
      TextEditingController(text: ref.read(searchOptionsProvider).query);
  bool _showAll = false;

  @override
  void dispose() {
    _scroll.dispose();
    _text.dispose();
    super.dispose();
  }

  void _update(SearchOptions options) {
    _showAll = false;
    ref.read(searchOptionsProvider.notifier).update(options);
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(searchOptionsProvider);
    final results = ref.watch(searchResultsProvider);
    final home = ref.watch(selectedCountryProvider);
    final homeName = ref
        .watch(countriesProvider)
        .value
        ?.where((c) => c.code == home)
        .firstOrNull
        ?.name;
    final allChannels = ref.watch(allChannelsProvider).value;
    final liveStations =
        ref.watch(liveListProvider).value?.stations ?? const <LiveStation>[];
    final categories = topCategories(allChannels?.values.toList() ?? const []);
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Search', style: typography.title),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final search = SearchBox(
              controller: _text,
              autofocus: true,
              placeholder: 'Channel, category or country',
              onChanged: (v) => _update(options.copyWith(query: v)),
              onSubmitted: (_) {
                final first = results.value?.firstOrNull?.channels.firstOrNull;
                if (first != null) watchChannel(ref, first);
              },
            );
            final scope = Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (homeName != null)
                  FilterChip(
                    label: 'In $homeName',
                    selected: !options.allCountries,
                    onPressed: () =>
                        _update(options.copyWith(allCountries: false)),
                  ),
                FilterChip(
                  label: 'All countries',
                  selected: options.allCountries || homeName == null,
                  onPressed: () =>
                      _update(options.copyWith(allCountries: true)),
                ),
              ],
            );
            // Narrow window: scope chips go under the search box.
            return constraints.maxWidth < 560
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [search, const SizedBox(height: 8), scope],
                  )
                : Row(
                    children: [
                      Expanded(child: search),
                      const SizedBox(width: 8),
                      scope,
                    ],
                  );
          }),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilterChipRow(children: [
                  for (final category in [null, ...categories])
                    FilterChip(
                      label: category == null ? 'All' : categoryLabel(category),
                      selected: options.category == category,
                      onPressed: () =>
                          _update(options.copyWith(category: () => category)),
                    ),
                ]),
              ),
              const SizedBox(width: 16),
              Checkbox(
                checked: options.workingOnly,
                onChanged: (v) =>
                    _update(options.copyWith(workingOnly: v ?? true)),
                content: const Text('Working only'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: results.when(
              loading: () => const SkeletonList(),
              error: (e, _) => MessageView.error(e.toString(),
                  onRetry: () => ref.invalidate(searchResultsProvider)),
              data: (groups) {
                if (options.query.trim().isEmpty && options.category == null) {
                  final total = allChannels?.length;
                  return EmptyState(
                    icon: WindowsIcons.search,
                    title: 'Search every channel',
                    message: total == null
                        ? 'Type a channel name, category or country.'
                        : 'Type a channel name, category or country to '
                            'search $total channels.',
                  );
                }
                final query = options.query.trim();
                // YouTube stations come last, in their own group, so they
                // are never mixed with the catalogue's channels.
                final lowerQuery = query.toLowerCase();
                final liveMatches = [
                  if (query.isNotEmpty)
                    for (final s in liveStations)
                      if ('${s.name} ${s.title ?? ''}'
                              .toLowerCase()
                              .contains(lowerQuery) &&
                          (!options.workingOnly || s.isLive))
                        s,
                ];
                Widget groupHeader(Widget leading, String title, int count,
                        String action, VoidCallback onAction) =>
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                      decoration: BoxDecoration(
                        border:
                            Border(bottom: BorderSide(color: palette.border)),
                      ),
                      child: Row(
                        children: [
                          leading,
                          const SizedBox(width: 10),
                          Text(title, style: typography.bodyStrong),
                          const SizedBox(width: 8),
                          Text('$count',
                              style: typography.caption
                                  ?.copyWith(color: palette.muted)),
                          const Spacer(),
                          HyperlinkButton(
                              onPressed: onAction, child: Text(action)),
                        ],
                      ),
                    );
                if (groups.isEmpty && liveMatches.isEmpty) {
                  final narrowed = !options.allCountries && homeName != null;
                  final filtered =
                      options.category != null || options.workingOnly;
                  return EmptyState(
                    icon: WindowsIcons.search,
                    title: query.isEmpty
                        ? 'No channels match'
                        : 'No channels match "$query"',
                    message: narrowed
                        ? 'Nothing in $homeName. The channel may be listed '
                            'under another country.'
                        : 'Check the spelling, or try a shorter name.',
                    actionLabel: narrowed
                        ? 'Search all countries'
                        : filtered
                            ? 'Clear filters'
                            : null,
                    onAction: narrowed
                        ? () => _update(options.copyWith(allCountries: true))
                        : filtered
                            ? () => _update(options.copyWith(
                                category: () => null, workingOnly: false))
                            : null,
                  );
                }
                final count =
                    groups.fold<int>(0, (n, g) => n + g.channels.length);
                final shown = _showAll || groups.length <= _firstGroups
                    ? groups
                    : groups.take(_firstGroups).toList();
                return ListView(
                  controller: _scroll,
                  // Room for the scrollbar.
                  padding: const EdgeInsets.only(right: 16, bottom: 24),
                  children: [
                    if (groups.isNotEmpty) ...[
                      Text(
                        '$count ${count == 1 ? 'channel' : 'channels'} in '
                        '${groups.length} '
                        '${groups.length == 1 ? 'country' : 'countries'}',
                        style: typography.bodyStrong,
                      ),
                      const SizedBox(height: 12),
                    ],
                    for (final group in shown) ...[
                      groupHeader(
                        CountryCodeBadge(group.country.code),
                        group.country.name,
                        group.channels.length,
                        'Open country',
                        () {
                          ref
                              .read(selectedCountryProvider.notifier)
                              .select(group.country.code);
                          ref
                              .read(currentViewProvider.notifier)
                              .show(AppView.home);
                        },
                      ),
                      for (final c in group.channels.take(_perGroup))
                        SizedBox(
                          height: 56,
                          child: SelectableRow(
                            leading: ChannelLogo(name: c.name, url: c.logoUrl),
                            title: c.name,
                            subtitle:
                                c.categories.map(categoryLabel).join(', '),
                            selected: false,
                            trailing: NowPlayingIndicator(channelId: c.id),
                            onPressed: () => watchChannel(ref, c),
                          ),
                        ),
                      if (group.channels.length > _perGroup)
                        Padding(
                          padding: const EdgeInsets.only(left: 10, top: 4),
                          child: Text(
                            'and ${group.channels.length - _perGroup} more: '
                            'open the country to see them all',
                            style: typography.caption
                                ?.copyWith(color: palette.muted),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                    if (shown.length < groups.length)
                      Center(
                        child: Button(
                          onPressed: () => setState(() => _showAll = true),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Show ${groups.length - shown.length} '
                                    'more countries'),
                                const SizedBox(width: 10),
                                Icon(WindowsIcons.chevron_down,
                                    size: 10, color: palette.muted),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (liveMatches.isNotEmpty) ...[
                      if (groups.isNotEmpty) const SizedBox(height: 16),
                      groupHeader(
                        Icon(WindowsIcons.streaming,
                            size: 16, color: palette.muted),
                        'YouTube Live',
                        liveMatches.length,
                        'Open YouTube Live',
                        () => ref
                            .read(currentViewProvider.notifier)
                            .show(AppView.live),
                      ),
                      for (final s in liveMatches)
                        SizedBox(
                          height: 56,
                          child: Opacity(
                            opacity: s.isLive ? 1 : 0.55,
                            child: SelectableRow(
                              leading:
                                  ChannelLogo(name: s.name, url: s.logoUrl),
                              title: s.name,
                              subtitle: liveCaption(s),
                              selected: false,
                              trailing: NowPlayingIndicator(
                                  channelId: s.toChannel().id),
                              onPressed: () => watchChannel(ref, s.toChannel()),
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
