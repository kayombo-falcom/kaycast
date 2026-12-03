import 'package:fluent_ui/fluent_ui.dart';

import '../../player/presentation/player_view.dart';
import 'channel_list.dart';
import 'country_panel.dart';

/// Three panes: countries, channels, player.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final border = FluentTheme.of(context).resources.dividerStrokeColorDefault;
    return ScaffoldPage(
      padding: EdgeInsets.zero,
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 240, child: CountryPanel()),
          Container(width: 1, color: border),
          const SizedBox(width: 320, child: ChannelList()),
          Container(width: 1, color: border),
          const Expanded(child: PlayerView()),
        ],
      ),
    );
  }
}
