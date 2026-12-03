import 'package:fluent_ui/fluent_ui.dart';

import '../../../../app/theme.dart';
import '../../../catalog/domain/entities.dart';

/// A channel in the Home grid: large logo tile with a LIVE or Offline
/// badge, then the name and categories.
class ChannelCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;
    final logo = channel.logoUrl;
    final letter = Text(
      channel.name.isEmpty ? '?' : channel.name.characters.first.toUpperCase(),
      style: typography.title?.copyWith(color: palette.muted),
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
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(AppRadius.panel),
                    border: Border.all(
                      width: 2,
                      color: states.contains(WidgetState.hovered)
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
                                cacheWidth: (200 *
                                        MediaQuery.devicePixelRatioOf(context))
                                    .round(),
                                errorBuilder: (_, __, ___) => letter,
                              ),
                      ),
                      Positioned(
                        top: -12,
                        left: -12,
                        child: _Badge(offline: offline),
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
                        : channel.categories.join(', '),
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

class _Badge extends StatelessWidget {
  const _Badge({required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: offline ? const Color(0xCC000000) : AppColors.live,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        offline ? 'OFFLINE' : 'LIVE',
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
