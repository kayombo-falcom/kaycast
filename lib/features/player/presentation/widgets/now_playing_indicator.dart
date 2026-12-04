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

  /// As a PLAYING pill in the style of the LIVE badge it takes the place
  /// of, cross-fading with [fallback].
  final bool badge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final indicator = _indicator(context, ref);
    if (!badge) return indicator ?? fallback;
    return AnimatedSwitcher(
      duration: kAppTransition,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...previous, if (current != null) current],
      ),
      child: indicator ?? fallback,
    );
  }

  Widget? _indicator(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playbackProvider);
    if (playback.channel?.id != channelId) return null;

    final color = badge ? AppColors.white : AppPalette.of(context).highlight;
    final player = ref.watch(playerProvider);
    final Widget? mark = switch (playback.phase) {
      PlaybackPhase.connecting ||
      PlaybackPhase.tryingBackup ||
      PlaybackPhase.buffering =>
        SizedBox.square(
            dimension: 12,
            child: ProgressRing(strokeWidth: 2, activeColor: color)),
      PlaybackPhase.playing => StreamBuilder<bool>(
          stream: player.stream.playing,
          initialData: player.state.playing,
          builder: (context, snap) =>
              _SoundBars(color: color, moving: snap.data ?? false),
        ),
      _ => null,
    };
    if (mark == null) return null;

    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: mark),
        SizedBox(width: badge ? 5 : 6),
        Text(
          badge ? 'PLAYING' : 'Playing',
          style: badge
              ? const TextStyle(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                )
              : FluentTheme.of(context)
                  .typography
                  .caption
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
    if (!badge) return label;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(AppRadius.pill),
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
