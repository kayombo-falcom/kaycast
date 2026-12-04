import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/filter_chip.dart';
import '../../../shared/widgets/message_view.dart';
import '../../../shared/widgets/search_box.dart';
import '../../../shared/widgets/section_title.dart';
import '../../../shared/widgets/skeleton_box.dart';
import '../../../shared/widgets/skeleton_pulse.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../catalog/presentation/country_picker_dialog.dart';
import '../../catalog/presentation/sidebar/country_code_badge.dart';
import '../../library/presentation/library_providers.dart';
import '../../search/presentation/search_providers.dart';
import '../../youtube_live/presentation/live_providers.dart';
import 'widgets/channel_card.dart';
import 'widgets/channel_grid_skeleton.dart';
import 'widgets/home_hero.dart';

/// Home: hero, categories and channel grids. Until a country is chosen it
/// suggests channels from around the world.
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

/// The category chosen on Home. Kept while watching a channel; cleared when
/// the country changes, since each country has its own categories.
class _HomeCategory extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(selectedCountryProvider);
    return null;
  }

  void select(String? category) => state = category;
}

final _homeCategoryProvider =
    NotifierProvider<_HomeCategory, String?>(_HomeCategory.new);

class _HomeViewState extends ConsumerState<HomeView> {
  /// Channels in the "News from around the world" row.
  static const int _worldNews = 10;

  /// Channels suggested when no country is chosen, and the most from one
  /// country, so no country fills the grid.
  static const int _suggestions = 48;
  static const int _perCountry = 3;

  final _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Opens Search with the typed text carried over.
  void _searchAllCountries() {
    final query = ref.read(searchQueryProvider);
    ref.read(currentViewProvider.notifier).show(AppView.search);
    ref.read(searchOptionsProvider.notifier).start(query, allCountries: true);
  }

  /// A few working channels from each country in turn, biggest catalogues
  /// first.
  static List<Channel> _mix(Iterable<Channel> channels) {
    final byCountry = <String, List<Channel>>{};
    for (final c in channels) {
      byCountry.putIfAbsent(c.countryCode, () => []).add(c);
    }
    final lists = byCountry.values.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final mixed = <Channel>[];
    for (var round = 0; round < _perCountry; round++) {
      for (final list in lists) {
        if (round < list.length) mixed.add(list[round]);
        if (mixed.length == _suggestions) return mixed;
      }
    }
    return mixed;
  }

  @override
  Widget build(BuildContext context) {
    final code = ref.watch(selectedCountryProvider);
    final countries = {
      for (final c in ref.watch(countriesProvider).value ?? const <Country>[])
        c.code: c,
    };
    final countryName = code == null ? null : countries[code]?.name ?? code;
    final allChannelsAsync = ref.watch(allChannelsProvider);
    final allChannels = allChannelsAsync.value;
    final channels = code == null
        ? allChannelsAsync.whenData((all) => all.values.toList())
        : ref.watch(channelsProvider);
    final offline = ref.watch(offlineChannelsProvider).value ?? const {};
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    final query = ref.watch(searchQueryProvider).trim();
    final selectedCategory = ref.watch(_homeCategoryProvider);

    final all = channels.value ?? const <Channel>[];
    final categories = topCategories(all);
    var shown = selectedCategory == null
        ? all
        : all.where((c) => c.categories.contains(selectedCategory)).toList();
    if (code == null) {
      final lower = query.toLowerCase();
      shown = query.isEmpty
          ? _mix(shown.where((c) => !offline.containsKey(c.id)))
          : shown.where((c) => c.name.toLowerCase().contains(lower)).toList();
    }

    // Last watched, else the first working channel.
    final lastId = ref.watch(historyProvider).value?.firstOrNull;
    final last = lastId == null ? null : allChannels?[lastId];
    final featured = (code == null ? shown : all)
        .where((c) => !offline.containsKey(c.id))
        .firstOrNull;
    // Hidden while searching, so matches sit right under the search box.
    final hero = query.isEmpty ? last ?? featured : null;

    final worldNews = code != null && query.isEmpty && selectedCategory == null
        ? (allChannels?.values ?? const <Channel>[])
            .where((c) =>
                c.countryCode != code &&
                c.categories.contains('news') &&
                !offline.containsKey(c.id))
            .take(_worldNews)
            .toList()
        : const <Channel>[];

    Widget card(Channel c) => ChannelCard(
          channel: c,
          offline: offline.containsKey(c.id),
          favorite: favorites.contains(c.id),
          onPressed: () => watchChannel(ref, c),
        );

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          sliver: SliverList.list(children: [
            _TopRow(
              code: code,
              countryName: countryName,
              onSearchAll: _searchAllCountries,
              onPlayFirst: () {
                final first = shown
                        .where((c) => !offline.containsKey(c.id))
                        .firstOrNull ??
                    shown.firstOrNull;
                if (first != null) watchChannel(ref, first);
              },
            ),
            _LiveOnYouTube(code: code, countryName: countryName),
            const SizedBox(height: 24),
            if (hero != null)
              HomeHero(
                channel: hero,
                label: last != null
                    ? 'Continue watching'
                    : countryName == null
                        ? 'Featured'
                        : 'Featured in $countryName',
                countryName: countries[hero.countryCode]?.name ?? '',
              )
            else if (channels.isLoading && query.isEmpty)
              const SkeletonPulse(
                child: SkeletonBox(height: 260, radius: AppRadius.large),
              ),
            if (categories.isNotEmpty) ...[
              const SizedBox(height: 24),
              FilterChipRow(children: [
                for (final category in [null, ...categories])
                  FilterChip(
                    label: category == null ? 'All' : categoryLabel(category),
                    selected: selectedCategory == category,
                    onPressed: () => ref
                        .read(_homeCategoryProvider.notifier)
                        .select(category),
                  ),
              ]),
            ],
          ]),
        ),
        SliverToBoxAdapter(
          child: SectionTitle(
            countryName == null
                ? 'Suggested from around the world'
                : 'Live in $countryName',
            count: channels.hasValue ? '${shown.length} channels' : null,
          ),
        ),
        channels.when(
          loading: () => const SliverToBoxAdapter(
            child: SizedBox(height: 420, child: ChannelGridSkeleton()),
          ),
          error: (e, _) => SliverFillRemaining(
            hasScrollBody: false,
            child: MessageView.error(
              e.toString(),
              onRetry: () => code == null
                  ? ref.invalidate(allChannelsProvider)
                  : ref.invalidate(channelsProvider),
            ),
          ),
          data: (_) => shown.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: WindowsIcons.search,
                    title: query.isEmpty
                        ? 'No channels here'
                        : 'No channels match "$query"',
                    message: query.isEmpty
                        ? 'Try another category.'
                        : code == null
                            ? 'Check the spelling, or try a shorter name.'
                            : 'It may be listed under another country.',
                    actionLabel: query.isEmpty || code == null
                        ? null
                        : 'Search all countries',
                    onAction: query.isEmpty || code == null
                        ? null
                        : _searchAllCountries,
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  sliver: SliverGrid.builder(
                    gridDelegate: ChannelGridSkeleton.gridDelegate,
                    itemCount: shown.length,
                    itemBuilder: (context, i) => card(shown[i]),
                  ),
                ),
        ),
        if (worldNews.isNotEmpty) ...[
          const SliverToBoxAdapter(
              child: SectionTitle('News from around the world')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            sliver: SliverGrid.builder(
              gridDelegate: ChannelGridSkeleton.gridDelegate,
              itemCount: worldNews.length,
              itemBuilder: (context, i) => card(worldNews[i]),
            ),
          ),
        ] else
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

/// "3 stations in Tanzania are live on YouTube", linking to YouTube Live
/// filtered to that country. Hidden when none are.
class _LiveOnYouTube extends ConsumerWidget {
  const _LiveOnYouTube({required this.code, required this.countryName});

  /// Null when no country is chosen: counts every station.
  final String? code;
  final String? countryName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = (ref.watch(liveListProvider).value?.stations ?? const [])
        .where((s) => s.isLive && (code == null || s.countryCode == code))
        .length;
    if (live == 0) return const SizedBox.shrink();
    final typography = FluentTheme.of(context).typography;
    final stations = live == 1 ? '1 station' : '$live stations';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                color: AppColors.live, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            countryName == null
                ? '$stations live on YouTube'
                : '$stations in $countryName live on YouTube',
            style: typography.caption
                ?.copyWith(color: AppPalette.of(context).muted),
          ),
          HyperlinkButton(
            onPressed: () {
              ref.read(liveCountryProvider.notifier).select(code);
              ref.read(currentViewProvider.notifier).show(AppView.live);
            },
            child: const Text('Open YouTube Live'),
          ),
        ],
      ),
    );
  }
}

/// Search, the country button, pin, and when the list was last updated.
class _TopRow extends ConsumerWidget {
  const _TopRow({
    required this.code,
    required this.countryName,
    required this.onSearchAll,
    required this.onPlayFirst,
  });

  /// Null when no country is chosen.
  final String? code;
  final String? countryName;
  final VoidCallback onSearchAll;

  /// Enter in the search box: play the best match.
  final VoidCallback onPlayFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;
    final code = this.code;
    final countryName = this.countryName;
    final pinned =
        (ref.watch(pinnedCountriesProvider).value ?? const []).contains(code);
    final updated = ref.watch(lastUpdatedProvider).value;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 280, maxWidth: 520),
          child: IntrinsicWidth(
            child: SearchBox(
              placeholder: countryName == null
                  ? 'Search channels'
                  : 'Search in $countryName',
              onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
              onSubmitted: (_) => onPlayFirst(),
            ),
          ),
        ),
        HyperlinkButton(
          onPressed: onSearchAll,
          child: const Text('All countries'),
        ),
        Tooltip(
          message: code == null ? 'Show one country' : 'Change country',
          child: Button(
            onPressed: () => showCountryPicker(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (code != null) ...[
                    CountryCodeBadge(code),
                    const SizedBox(width: 10),
                  ],
                  Text(countryName ?? 'Choose a country',
                      style: typography.bodyStrong),
                  const SizedBox(width: 8),
                  Icon(WindowsIcons.chevron_down,
                      size: 10, color: palette.muted),
                ],
              ),
            ),
          ),
        ),
        if (code != null)
          Tooltip(
            message: pinned ? 'Unpin from the sidebar' : 'Pin to the sidebar',
            child: IconButton(
              icon: Icon(
                  pinned ? WindowsIcons.pinned_fill : WindowsIcons.pinned,
                  size: 16,
                  color: pinned ? palette.highlight : palette.muted),
              onPressed: () =>
                  ref.read(pinnedCountriesProvider.notifier).toggle(code),
            ),
          ),
        if (updated != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                    color: AppColors.online, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text('Channel list updated ${_ago(updated)}',
                  style: typography.caption?.copyWith(color: palette.muted)),
            ],
          ),
      ],
    );
  }

  static String _ago(DateTime time) {
    final d = DateTime.now().difference(time);
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    return d.inDays == 1 ? 'yesterday' : '${d.inDays} days ago';
  }
}
