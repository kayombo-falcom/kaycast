import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets/channel_logo.dart';
import '../../../shared/widgets/message_view.dart';
import '../../../shared/widgets/search_box.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../catalog/presentation/country_picker_dialog.dart';
import '../../library/presentation/library_providers.dart';
import '../../onboarding/welcome_view.dart';
import '../../search/presentation/search_providers.dart';
import 'widgets/channel_card.dart';

/// The selected country's channels as a grid, with Continue watching and
/// category filters. Shows the welcome screen until a country is chosen.
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  final _scroll = SmoothScrollController();
  String? _category;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = ref.watch(selectedCountryProvider);
    if (code == null) return const WelcomeView();

    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final country = ref
        .watch(countriesProvider)
        .value
        ?.where((c) => c.code == code)
        .firstOrNull;
    final channels = ref.watch(channelsProvider);
    final offline = ref.watch(offlineChannelsProvider).value ?? const {};
    final favorites = ref.watch(favoritesProvider).value ?? const [];
    final pinned =
        (ref.watch(pinnedCountriesProvider).value ?? const []).contains(code);
    final lastId = ref.watch(historyProvider).value?.firstOrNull;
    final last =
        lastId == null ? null : ref.watch(allChannelsProvider).value?[lastId];

    final all = channels.value ?? const <Channel>[];
    final categories = topCategories(all, 8);
    final shown = _category == null
        ? all
        : all.where((c) => c.categories.contains(_category)).toList();

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          sliver: SliverList.list(children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(country?.name ?? code, style: typography.title),
                Text('${all.length} channels',
                    style: typography.body?.copyWith(color: palette.muted)),
                Button(
                  onPressed: () => showCountryPicker(context),
                  child: const Text('Change country'),
                ),
                Tooltip(
                  message:
                      pinned ? 'Unpin from the sidebar' : 'Pin to the sidebar',
                  child: IconButton(
                    icon: Icon(
                        pinned ? FluentIcons.pinned_fill : FluentIcons.pinned,
                        size: 16,
                        color: pinned ? palette.highlight : palette.muted),
                    onPressed: () => ref
                        .read(pinnedCountriesProvider.notifier)
                        .toggle(code),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SearchBox(
                    placeholder: 'Search in ${country?.name ?? code}',
                    onChanged: (v) =>
                        ref.read(searchQueryProvider.notifier).set(v),
                  ),
                ),
                const SizedBox(width: 8),
                HyperlinkButton(
                  onPressed: () {
                    ref.read(searchOptionsProvider.notifier).start(
                        ref.read(searchQueryProvider),
                        allCountries: true);
                    ref.read(currentViewProvider.notifier).show(AppView.search);
                  },
                  child: const Text('Search all countries'),
                ),
              ],
            ),
            if (last != null) ...[
              const SizedBox(height: 20),
              _ContinueWatching(channel: last),
            ],
            const SizedBox(height: 20),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final category in [null, ...categories])
                  ToggleButton(
                    checked: _category == category,
                    onChanged: (_) => setState(() => _category = category),
                    child: Text(category == null
                        ? 'All'
                        : categoryLabel(category)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ]),
        ),
        channels.when(
          loading: () => const SliverFillRemaining(
              child: MessageView.loading('Loading channels...')),
          error: (e, _) => SliverFillRemaining(
            child: MessageView.error(e.toString(),
                onRetry: () => ref.invalidate(channelsProvider)),
          ),
          data: (_) => shown.isEmpty
              ? const SliverFillRemaining(
                  hasScrollBody: false,
                  child: MessageView('No channels found.'),
                )
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 240,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.15,
                    ),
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
                  ),
                ),
        ),
      ],
    );
  }
}

/// The last channel watched, one click away.
class _ContinueWatching extends ConsumerWidget {
  const _ContinueWatching({required this.channel});

  final Channel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          ChannelLogo(name: channel.name, url: channel.logoUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Continue watching',
                    style: typography.caption
                        ?.copyWith(color: palette.highlight)),
                Text(channel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.bodyStrong),
              ],
            ),
          ),
          FilledButton(
            onPressed: () => watchChannel(ref, channel),
            child: const Text('Watch'),
          ),
        ],
      ),
    );
  }
}
