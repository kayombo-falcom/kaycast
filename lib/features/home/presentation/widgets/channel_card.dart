import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/logo_tile_color.dart';
import '../../../catalog/domain/entities.dart';
import '../../../player/presentation/player_providers.dart';
import '../../../player/presentation/widgets/now_playing_indicator.dart';
import '../../../search/presentation/search_providers.dart';
import 'live_badge.dart';

/// A channel in the Home grid: large logo tile, coloured to suit the logo,
/// with a LIVE, Offline or Playing badge, then the name and categories.
class ChannelCard extends ConsumerWidget {
  const ChannelCard({
    super.key,
    required this.channel,
    required this.offline,
    required this.favorite,
    required this.onPressed,
  });

  final Channel channel;
  final bool offline;
  final bool favorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;
    final logo = channel.logoUrl;
    final logoWidth = (200 * MediaQuery.devicePixelRatioOf(context)).round();
    final tile =
        ref.watch(logoTileColorProvider((url: logo, width: logoWidth))).value;
    final playing =
        ref.watch(playbackProvider.select((p) => p.channel?.id == channel.id));
    final letter = Text(
      channel.name.isEmpty ? '?' : channel.name.characters.first.toUpperCase(),
      style: typography.title?.copyWith(color: AppColors.accent),
    );

    return HoverButton(
      onPressed: onPressed,
      builder: (context, states) => FocusBorder(
        focused: states.contains(WidgetState.focused),
        child: Opacity(
          opacity: offline ? 0.55 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: AnimatedContainer(
                  duration: kAppTransition,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: tile ?? AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.panel),
                    border: Border.all(
                      width: 2,
                      color: playing || states.contains(WidgetState.hovered)
                          ? palette.highlight
                          : palette.border,
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      Center(
                        child: logo == null
                            ? letter
                            : Image.network(
                                logo,
                                fit: BoxFit.contain,
                                cacheWidth: logoWidth,
                                errorBuilder: (_, __, ___) => letter,
                              ),
                      ),
                      Positioned(
                        top: -12,
                        left: -12,
                        child: NowPlayingIndicator(
                          channelId: channel.id,
                          badge: true,
                          fallback: LiveBadge(offline: offline),
                        ),
                      ),
                      if (favorite)
                        Positioned(
                          top: -12,
                          right: -12,
                          child: Icon(FluentIcons.favorite_star_fill,
                              size: 14, color: palette.highlight),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                channel.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.bodyStrong,
              ),
              Text(
                offline
                    ? 'Offline right now'
                    : channel.categories.isEmpty
                        ? ' '
                        : channel.categories.map(categoryLabel).join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.caption?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
