import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/navigation.dart';
import '../../../../app/theme.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../playback_controller.dart';
import '../player_providers.dart';
import 'play_pause_button.dart';
import 'video_surface.dart';

/// Draggable video card shown while browsing, so the channel stays in view.
/// Fills its parent; only the card takes clicks.
class MiniPlayer extends ConsumerStatefulWidget {
  const MiniPlayer({super.key});

  @override
  ConsumerState<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends ConsumerState<MiniPlayer> {
  static const double _margin = 12;

  final _cardKey = GlobalKey();
  bool _shrunk = false;

  /// Distance from the right and bottom edges.
  Offset _gap = const Offset(20, 20);

  /// Measured while dragging; sizes can't be read during build.
  Size _cardSize = const Size(320, 240);

  Offset _clamp(Offset gap, Size area) {
    final card = _cardSize;
    double fit(double value, double room) =>
        value.clamp(_margin, (room - _margin).clamp(_margin, double.infinity));
    return Offset(fit(gap.dx, area.width - card.width),
        fit(gap.dy, area.height - card.height));
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;
    final playback = ref.watch(playbackProvider);
    final channel = playback.channel;
    if (channel == null) return const SizedBox.shrink();
    void expand() =>
        ref.read(currentViewProvider.notifier).show(AppView.watching);

    Widget action(String tooltip, IconData icon, VoidCallback onPressed) =>
        Tooltip(
          message: tooltip,
          child: IconButton(
            icon: Icon(icon, size: 14),
            onPressed: onPressed,
          ),
        );

    final card = AnimatedContainer(
      key: _cardKey,
      duration: kAppTransition,
      curve: Curves.easeOutCubic,
      width: _shrunk ? 280 : 320,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: Border.all(color: palette.border),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSize(
            duration: kAppTransition,
            curve: Curves.easeOutCubic,
            child: _shrunk
                ? const SizedBox(width: double.infinity)
                : AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const VideoSurface(),
                        if (switch (playback.phase) {
                          PlaybackPhase.connecting ||
                          PlaybackPhase.tryingBackup ||
                          PlaybackPhase.buffering =>
                            true,
                          _ => false,
                        })
                          const IgnorePointer(
                              child: Center(child: ProgressRing())),
                      ],
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Open the player',
                    child: GestureDetector(
                      onTap: expand,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(channel.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: typography.bodyStrong),
                          Text(playback.status ?? 'Live',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: typography.caption
                                  ?.copyWith(color: palette.muted)),
                        ],
                      ),
                    ),
                  ),
                ),
                const PlayPauseButton(),
                action(
                  _shrunk ? 'Show video' : 'Shrink',
                  _shrunk ? WindowsIcons.chevron_up : WindowsIcons.chevron_down,
                  () => setState(() => _shrunk = !_shrunk),
                ),
                action('Expand', WindowsIcons.full_screen, expand),
                action('Stop and close', WindowsIcons.chrome_close,
                    ref.read(selectedChannelProvider.notifier).clear),
              ],
            ),
          ),
        ],
      ),
    );

    return LayoutBuilder(builder: (context, box) {
      final area = box.biggest;
      final gap = _clamp(_gap, area);
      return Stack(
        children: [
          Positioned(
            right: gap.dx,
            bottom: gap.dy,
            child: MouseRegion(
              cursor: SystemMouseCursors.move,
              child: GestureDetector(
                onPanUpdate: (details) => setState(() {
                  _cardSize = _cardKey.currentContext?.size ?? _cardSize;
                  _gap = _clamp(gap - details.delta, area);
                }),
                child: card,
              ),
            ),
          ),
        ],
      );
    });
  }
}
