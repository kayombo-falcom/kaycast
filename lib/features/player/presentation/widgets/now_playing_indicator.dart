import 'dart:math' as math;

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../playback_controller.dart';
import '../player_providers.dart';

/// "Playing" with sound bars while [channelId] is the channel playing, or a
/// small ring while it loads. Otherwise shows [fallback].
class NowPlayingIndicator extends ConsumerWidget {
  const NowPlayingIndicator({
    super.key,
    required this.channelId,
    this.fallback = const SizedBox.shrink(),
    this.badge = false,
  });

  final String channelId;
  final Widget fallback;

  /// In a pill, to sit over a channel's logo.
  final bool badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playbackProvider);
    if (playback.channel?.id != channelId) return fallback;

    final palette = AppPalette.of(context);
    final color = palette.highlight;
    final player = ref.watch(playerProvider);
    final Widget? mark = switch (playback.phase) {
      PlaybackPhase.connecting ||
      PlaybackPhase.tryingBackup ||
      PlaybackPhase.buffering =>
        const SizedBox.square(
            dimension: 12, child: ProgressRing(strokeWidth: 2)),
      PlaybackPhase.playing => StreamBuilder<bool>(
          stream: player.stream.playing,
          initialData: player.state.playing,
          builder: (context, snap) =>
              _SoundBars(color: color, moving: snap.data ?? false),
        ),
      _ => null,
    };
    if (mark == null) return fallback;

    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: mark),
        const SizedBox(width: 6),
        Text(
          'Playing',
          style: FluentTheme.of(context)
              .typography
              .caption
              ?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
    if (!badge) return label;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color),
      ),
      child: label,
    );
  }
}

/// Three bars that rise and fall while [moving], unless the system asks
/// for reduced motion.
class _SoundBars extends StatefulWidget {
  const _SoundBars({required this.color, required this.moving});

  final Color color;
  final bool moving;

  @override
  State<_SoundBars> createState() => _SoundBarsState();
}

class _SoundBarsState extends State<_SoundBars>
    with SingleTickerProviderStateMixin {
  static const double _size = 12;

  late final _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));

  void _sync() {
    if (widget.moving && !MediaQuery.disableAnimationsOf(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_SoundBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 2.5,
                height: _size *
                    (0.35 +
                        0.65 *
                            math
                                .sin(math.pi * (_controller.value + i / 3))
                                .abs()),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
