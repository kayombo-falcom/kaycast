import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/catalog/presentation/catalog_providers.dart';
import '../../features/catalog/presentation/country_picker_dialog.dart';
import '../../features/catalog/presentation/sidebar/country_code_badge.dart';
import '../../features/catalog/presentation/sidebar/refresh_button.dart';
import '../../features/library/presentation/library_providers.dart';
import '../../features/feedback/presentation/feedback_dialog.dart';
import '../../features/settings/presentation/about_dialog.dart';
import '../../features/settings/presentation/theme_toggle.dart';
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
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;

    Widget item(AppView target, IconData icon, String title,
            {String? subtitle}) =>
        SizedBox(
          height: subtitle == null ? 40 : 52,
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
              item(AppView.home, FluentIcons.home, 'Home'),
              item(AppView.search, FluentIcons.search, 'Search'),
              item(AppView.favorites, FluentIcons.favorite_star,
                  favorites == 0 ? 'Favorites' : 'Favorites ($favorites)'),
              item(AppView.recent, FluentIcons.history, 'Recently watched'),
              if (playing != null)
                item(AppView.watching, FluentIcons.play, 'Now watching',
                    subtitle: playing.name),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 20, 10, 6),
                child: Text('Countries',
                    style: typography.caption?.copyWith(color: palette.muted)),
              ),
              for (final code in pinned)
                SizedBox(
                  height: 40,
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
                height: 40,
                child: SelectableRow(
                  leading:
                      Icon(FluentIcons.globe, size: 16, color: palette.muted),
                  title: 'All countries (Ctrl+K)',
                  selected: false,
                  onPressed: () => showCountryPicker(context),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              const RefreshButton(),
              const SizedBox(width: 4),
              const ThemeToggle(),
              const Spacer(),
              Tooltip(
                message: 'Send feedback',
                child: IconButton(
                  icon: Icon(FluentIcons.feedback,
                      size: 16, color: palette.muted),
                  onPressed: () => showFeedbackDialog(context),
                ),
              ),
              Tooltip(
                message: 'About KayCast',
                child: IconButton(
                  icon: Icon(FluentIcons.info, size: 16, color: palette.muted),
                  onPressed: () => showAboutKayCast(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
