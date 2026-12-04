import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/catalog/presentation/catalog_providers.dart';
import '../../features/catalog/presentation/country_picker_dialog.dart';
import '../../features/catalog/presentation/sidebar/country_code_badge.dart';
import '../../features/library/presentation/library_providers.dart';
import '../../features/settings/presentation/theme_toggle.dart';
import '../../features/youtube_live/presentation/live_providers.dart';
import '../../shared/widgets/selectable_row.dart';
import '../navigation.dart';
import '../theme.dart';

/// The app's menu: screens, pinned countries, and refresh and theme at the
/// bottom.
class AppSidebar extends ConsumerWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(currentViewProvider);
    final nav = ref.read(currentViewProvider.notifier);
    final playing = ref.watch(selectedChannelProvider);
    final pinned = ref.watch(pinnedCountriesProvider).value ?? const [];
    final names = {
      for (final c in ref.watch(countriesProvider).value ?? const [])
        c.code: c.name,
    };
    final selectedCountry = ref.watch(selectedCountryProvider);
    final favorites = ref.watch(favoritesProvider).value?.length ?? 0;
    final live = ref.watch(playableLiveChannelsProvider).length;
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;

    Widget item(AppView target, IconData icon, String title,
            {String? subtitle}) =>
        SizedBox(
          height: subtitle == null ? 44 : 52,
          child: SelectableRow(
            leading: Icon(icon,
                size: 16,
                color: view == target ? palette.highlight : palette.muted),
            title: title,
            subtitle: subtitle,
            selected: view == target,
            onPressed: () => nav.show(target),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(8),
            children: [
              item(AppView.home, WindowsIcons.home, 'Home'),
              item(AppView.search, WindowsIcons.search, 'Search'),
              item(AppView.live, WindowsIcons.streaming,
                  live == 0 ? 'YouTube Live' : 'YouTube Live ($live)'),
              item(AppView.favorites, WindowsIcons.favorite_star,
                  favorites == 0 ? 'Favorites' : 'Favorites ($favorites)'),
              item(AppView.recent, WindowsIcons.history, 'Recently watched'),
              if (playing != null)
                item(AppView.watching, WindowsIcons.play, 'Now watching',
                    subtitle: playing.name),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 20, 10, 6),
                child: Text('COUNTRIES',
                    style: typography.caption?.copyWith(
                        color: palette.muted,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.1)),
              ),
              for (final code in pinned)
                SizedBox(
                  height: 44,
                  child: SelectableRow(
                    leading: CountryCodeBadge(code),
                    title: names[code] ?? code,
                    selected: view == AppView.home && code == selectedCountry,
                    onPressed: () {
                      ref.read(selectedCountryProvider.notifier).select(code);
                      nav.show(AppView.home);
                    },
                  ),
                ),
              SizedBox(
                height: 44,
                child: SelectableRow(
                  leading:
                      Icon(WindowsIcons.globe, size: 16, color: palette.muted),
                  title: 'All countries',
                  selected: false,
                  onPressed: () => showCountryPicker(context),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              Expanded(
                  child: item(
                      AppView.settings, WindowsIcons.settings, 'Settings')),
              const ThemeToggle(),
            ],
          ),
        ),
      ],
    );
  }
}
