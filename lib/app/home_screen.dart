import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/home/presentation/home_view.dart';
import '../features/library/presentation/channel_collection_view.dart';
import '../features/player/presentation/player_providers.dart';
import '../features/player/presentation/watching_view.dart';
import '../features/player/presentation/widgets/mini_player.dart';
import '../features/search/presentation/search_view.dart';
import '../features/settings/presentation/settings_view.dart';
import '../features/update/presentation/update_banner.dart';
import '../features/youtube_live/presentation/live_view.dart';
import 'navigation.dart';
import 'theme.dart';
import 'widgets/app_sidebar.dart';
import 'widgets/offline_banner.dart';
import 'widgets/top_bar.dart';

/// The app shell: title bar, sidebar menu and the current screen. Full
/// screen shows only the player.
///
/// Keys: Ctrl+F search.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullscreen = ref.watch(fullscreenProvider);
    final view = ref.watch(currentViewProvider);
    final nav = ref.read(currentViewProvider.notifier);

    final Widget screen = fullscreen
        ? const WatchingView()
        : switch (view) {
            AppView.home => const HomeView(),
            AppView.search => const SearchView(),
            AppView.live => const LiveView(),
            AppView.favorites => const ChannelCollectionView.favorites(),
            AppView.recent => const ChannelCollectionView.recent(),
            AppView.watching => const WatchingView(),
            AppView.settings => const SettingsView(),
          };

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            nav.show(AppView.search),
      },
      child: Focus(
        autofocus: true,
        child: ScaffoldPage(
          padding: EdgeInsets.zero,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!fullscreen) const TopBar(),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!fullscreen) ...[
                      const SizedBox(width: 232, child: AppSidebar()),
                      Container(width: 1, color: AppPalette.of(context).border),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!fullscreen) ...[
                            const OfflineBanner(),
                            const UpdateBanner(),
                          ],
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: AnimatedSwitcher(
                                    duration: kAppTransition,
                                    child: KeyedSubtree(
                                        key: ValueKey(view), child: screen),
                                  ),
                                ),
                                if (!fullscreen && view != AppView.watching)
                                  const Positioned.fill(child: MiniPlayer()),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
