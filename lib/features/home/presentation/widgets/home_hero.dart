import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/navigation.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/logo_tile_color.dart';
import '../../../catalog/domain/entities.dart';
import '../../../library/presentation/library_providers.dart';
import '../../../player/presentation/player_providers.dart';
import '../../../player/presentation/widgets/now_playing_indicator.dart';
import '../../../search/presentation/search_providers.dart';
import 'live_badge.dart';

/// The big panel at the top of Home: the last channel watched, or a
/// featured one, with Watch live and Favorite.
class HomeHero extends ConsumerWidget {
  const HomeHero({
    super.key,
    required this.channel,
    required this.label,
    required this.countryName,
  });

  final Channel channel;

  /// For example "Continue watching".
  final String label;
  final String countryName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;
    final favorite =
        (ref.watch(favoritesProvider).value ?? const []).contains(channel.id);
    final quality = channel.streams.firstOrNull?.quality;
    final meta = [
      countryName,
      ...channel.categories.take(2).map(categoryLabel),
    ].join(' · ');
    final playing =
        ref.watch(playbackProvider.select((p) => p.channel?.id)) == channel.id;
    void watch() => watchChannel(ref, channel);
    final tile =
        logoTileColor(context, ref, channel.logoUrl, _Logo.width(context));
    final dark = FluentTheme.of(context).brightness == Brightness.dark;

    final thumbnail = HoverButton(
      onPressed: watch,
      builder: (context, states) => FocusBorder(
        focused: states.contains(WidgetState.focused),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: AnimatedContainer(
            duration: kAppTransition,
            decoration: BoxDecoration(
              color: tile,
              borderRadius: BorderRadius.circular(AppRadius.panel),
              border: Border.all(
                width: 2,
                color: states.contains(WidgetState.hovered)
                    ? palette.highlight
                    : palette.surface,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: FractionallySizedBox(
                    widthFactor: 0.4,
                    heightFactor: 0.4,
                    child: _Logo(channel: channel, fallbackSize: 48),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: NowPlayingIndicator(
                    channelId: channel.id,
                    badge: true,
                    fallback: const LiveBadge(),
                  ),
                ),
                if (quality != null)
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0x80000000),
                        borderRadius: BorderRadius.circular(AppRadius.small),
                      ),
                      child: Text(quality,
                          style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                Center(
                  child: AnimatedOpacity(
                    duration: kAppTransition,
                    opacity: playing ? 0 : 1,
                    child: AnimatedScale(
                      duration: kAppTransition,
                      scale: states.contains(WidgetState.hovered) ? 1.08 : 1,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: palette.highlight.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(WindowsIcons.play_solid,
                            size: 24, color: AppColors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: typography.caption?.copyWith(
            color: palette.highlight,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            AnimatedContainer(
              duration: kAppTransition,
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: tile,
                borderRadius: BorderRadius.circular(AppRadius.panel),
                border: Border.all(color: palette.border),
              ),
              child: _Logo(channel: channel, fallbackSize: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    channel.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        typography.title?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.body?.copyWith(color: palette.muted)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton(
              onPressed: watch,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(WindowsIcons.play_solid, size: 14),
                    const SizedBox(width: 10),
                    Text(playing ? 'Open player' : 'Watch live'),
                  ],
                ),
              ),
            ),
            Button(
              onPressed: () =>
                  ref.read(favoritesProvider.notifier).toggle(channel.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      favorite
                          ? WindowsIcons.favorite_star_fill
                          : WindowsIcons.favorite_star,
                      size: 14,
                      color: favorite ? palette.highlight : null,
                    ),
                    const SizedBox(width: 10),
                    Text(favorite ? 'In favorites' : 'Favorite'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // The app's only gradient. Navy into logo blue in dark mode; white
        // into a light wash of logo blue in light mode.
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  AppColors.primary,
                  Color.lerp(AppColors.primary, AppColors.brand, 0.55)!,
                ]
              : [
                  palette.surface,
                  Color.lerp(palette.surface, AppColors.brand, 0.14)!,
                ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: palette.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 720
            ? Row(
                children: [
                  Expanded(flex: 5, child: thumbnail),
                  const SizedBox(width: 28),
                  Expanded(flex: 4, child: info),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [thumbnail, const SizedBox(height: 20), info],
              ),
      ),
    );
  }
}

/// The channel's logo, or its first letter.
class _Logo extends StatelessWidget {
  const _Logo({required this.channel, required this.fallbackSize});

  final Channel channel;
  final double fallbackSize;

  /// Decode size, shared with the tile colour so the image is read once.
  static int width(BuildContext context) =>
      (240 * MediaQuery.devicePixelRatioOf(context)).round();

  @override
  Widget build(BuildContext context) {
    final letter = Center(
      child: Text(
        channel.name.isEmpty
            ? '?'
            : channel.name.characters.first.toUpperCase(),
        style: TextStyle(
          fontSize: fallbackSize,
          fontWeight: FontWeight.w800,
          color: AppPalette.of(context).muted,
        ),
      ),
    );
    final url = channel.logoUrl;
    if (url == null) return letter;
    return Image.network(
      url,
      fit: BoxFit.contain,
      cacheWidth: width(context),
      errorBuilder: (_, __, ___) => letter,
    );
  }
}
