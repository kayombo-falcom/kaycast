import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/filter_chip.dart';
import '../../../shared/widgets/message_view.dart';
import '../../../shared/widgets/search_box.dart';
import '../../../shared/widgets/skeleton_box.dart';
import '../../../shared/widgets/skeleton_pulse.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../catalog/presentation/country_picker_dialog.dart';
import '../../catalog/presentation/sidebar/country_code_badge.dart';
import '../../library/presentation/library_providers.dart';
import '../../onboarding/welcome_view.dart';
import '../../search/presentation/search_providers.dart';
import 'widgets/channel_card.dart';
import 'widgets/channel_grid_skeleton.dart';
import 'widgets/home_hero.dart';

/// Home: Continue watching (or a featured channel), category filters, the
/// selected country's channels and news from other countries. Shows the
/// welcome screen until a country is chosen.
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  /// Channels in the "News from around the world" row.
  static const int _worldNews = 10;

  final _scroll = SmoothScrollController();
  String? _category;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _searchAllCountries() {
    ref
        .read(searchOptionsProvider.notifier)
        .start(ref.read(searchQueryProvider), allCountries: true);
    ref.read(currentViewProvider.notifier).show(AppView.search);
  }

  @override
  Widget build(BuildContext context) {
    final code = ref.watch(selectedCountryProvider);
    if (code == null) return const WelcomeView();

    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final countries = {
      for (final c in ref.watch(countriesProvider).value ?? const <Country>[])
        c.code: c,
    };
    final countryName = countries[code]?.name ?? code;
    final channels = ref.watch(channelsProvider);
    final allChannels = ref.watch(allChannelsProvider).value;
    final offline = ref.watch(offlineChannelsProvider).value ?? const {};
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    final query = ref.watch(searchQueryProvider).trim();

    final all = channels.value ?? const <Channel>[];
    final categories = topCategories(all, 8);
    final shown = _category == null
        ? all
        : all.where((c) => c.categories.contains(_category)).toList();

    // Hero: the last channel watched, else this country's first working one.
    final lastId = ref.watch(historyProvider).value?.firstOrNull;
    final last = lastId == null ? null : allChannels?[lastId];
    final featured = all.where((c) => !offline.containsKey(c.id)).firstOrNull;
    // Hidden while searching, so matches show right under the search box.
    final hero = query.isEmpty ? last ?? featured : null;

    final worldNews = query.isEmpty && _category == null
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

    Widget sectionTitle(String title, {String? count}) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.subtitle
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
              if (count != null) ...[
                const SizedBox(width: 12),
                Text(count,
                    style: typography.body?.copyWith(color: palette.muted)),
              ],
            ],
          ),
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
            const SizedBox(height: 24),
            if (hero != null)
              HomeHero(
                channel: hero,
                label: last != null
                    ? 'Continue watching'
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
                    selected: _category == category,
                    onPressed: () => setState(() => _category = category),
                  ),
              ]),
            ],
          ]),
        ),
        SliverToBoxAdapter(
          child: sectionTitle(
            'Live in $countryName',
            count: channels.hasValue ? '${shown.length} channels' : null,
          ),
        ),
        channels.when(
          loading: () => const SliverToBoxAdapter(
            child: SizedBox(height: 420, child: ChannelGridSkeleton()),
          ),
          error: (e, _) => SliverFillRemaining(
            hasScrollBody: false,
            child: MessageView.error(e.toString(),
                onRetry: () => ref.invalidate(channelsProvider)),
          ),
          data: (_) => shown.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: FluentIcons.search,
                    title: query.isEmpty
                        ? 'No channels here'
                        : 'No channels match "$query"',
                    message: query.isEmpty
                        ? 'Try another category.'
                        : 'It may be listed under another country.',
                    actionLabel: query.isEmpty ? null : 'Search all countries',
                    onAction: query.isEmpty ? null : _searchAllCountries,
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
          SliverToBoxAdapter(child: sectionTitle('News from around the world')),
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

/// Search, the country button, pin, and when the list was last updated.
class _TopRow extends ConsumerWidget {
  const _TopRow({
    required this.code,
    required this.countryName,
    required this.onSearchAll,
    required this.onPlayFirst,
  });

  final String code;
  final String countryName;
  final VoidCallback onSearchAll;

  /// Enter in the search box: play the best match.
  final VoidCallback onPlayFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;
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
              placeholder: 'Search in $countryName',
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
          message: 'Change country (Ctrl+K)',
          child: Button(
            onPressed: () => showCountryPicker(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CountryCodeBadge(code),
                  const SizedBox(width: 10),
                  Text(countryName, style: typography.bodyStrong),
                  const SizedBox(width: 8),
                  Icon(FluentIcons.chevron_down,
                      size: 10, color: palette.muted),
                ],
              ),
            ),
          ),
        ),
        Tooltip(
          message: pinned ? 'Unpin from the sidebar' : 'Pin to the sidebar',
          child: IconButton(
            icon: Icon(pinned ? FluentIcons.pinned_fill : FluentIcons.pinned,
                size: 16, color: pinned ? palette.highlight : palette.muted),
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
