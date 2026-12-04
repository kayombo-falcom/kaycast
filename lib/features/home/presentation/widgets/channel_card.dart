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
    this.caption,
    this.previewUrl,
  });

  final Channel channel;
  final bool offline;
  final bool favorite;
  final VoidCallback onPressed;

  /// Replaces the categories line, for example a YouTube station's show.
  final String? caption;

  /// A frame of what's on, filling the tile in place of the logo.
  final String? previewUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;
    final logo = channel.logoUrl;
    final logoWidth = (200 * MediaQuery.devicePixelRatioOf(context)).round();
    final tile = logoTileColor(context, ref, logo, logoWidth);
    final playing =
        ref.watch(playbackProvider.select((p) => p.channel?.id == channel.id));
    final letter = Text(
      channel.name.isEmpty ? '?' : channel.name.characters.first.toUpperCase(),
      style: typography.title?.copyWith(color: palette.muted),
    );
    final logoImage = Center(
      child: logo == null
          ? letter
          : Image.network(
              logo,
              fit: BoxFit.contain,
              cacheWidth: logoWidth,
              errorBuilder: (_, __, ___) => letter,
            ),
    );
    final preview = previewUrl;
    // Badges overhang the tile's corner around a logo, and sit inside the
    // corner of a full-bleed preview.
    final badgeInset = preview == null ? -12.0 : 8.0;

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
                  padding: EdgeInsets.all(preview == null ? 20 : 0),
                  decoration: BoxDecoration(
                    color: tile,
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
                      if (preview == null)
                        logoImage
                      else
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppRadius.panel - 2),
                          child: Image.network(
                            preview,
                            fit: BoxFit.cover,
                            cacheWidth: logoWidth * 2,
                            errorBuilder: (_, __, ___) => logoImage,
                          ),
                        ),
                      Positioned(
                        top: badgeInset,
                        left: badgeInset,
                        child: NowPlayingIndicator(
                          channelId: channel.id,
                          badge: true,
                          fallback: LiveBadge(offline: offline),
                        ),
                      ),
                      if (favorite)
                        Positioned(
                          top: badgeInset,
                          right: badgeInset,
                          child: Icon(WindowsIcons.favorite_star_fill,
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
                caption ??
                    (offline
                        ? 'Offline right now'
                        : channel.categories.isEmpty
                            ? ' '
                            : channel.categories.map(categoryLabel).join(', ')),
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
