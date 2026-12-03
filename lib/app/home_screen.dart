import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/catalog/presentation/catalog_providers.dart';
import '../features/catalog/presentation/channels/channel_list.dart';
import '../features/catalog/presentation/sidebar/country_panel.dart';
import '../features/player/presentation/player_providers.dart';
import '../features/player/presentation/player_view.dart';
import 'theme.dart';
import 'widgets/top_bar.dart';

/// Top bar over three panes: countries, channels (once a country is
/// chosen) and the player. Full screen shows only the player.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullscreen = ref.watch(fullscreenProvider);
    final hasCountry = ref.watch(selectedCountryProvider) != null;
    final divider = Container(width: 1, color: AppPalette.of(context).border);

    return ScaffoldPage(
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
                  const SizedBox(width: 260, child: CountryPanel()),
                  divider,
                  AnimatedSize(
                    duration: kAppTransition,
                    curve: Curves.easeOutCubic,
                    alignment: AlignmentDirectional.centerStart,
                    child: hasCountry
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(width: 320, child: ChannelList()),
                              divider,
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
                const Expanded(child: PlayerView()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
