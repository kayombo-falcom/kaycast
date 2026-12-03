import 'dart:async';

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../catalog/presentation/catalog_providers.dart';
import 'player_providers.dart';
import 'widgets/channel_switcher.dart';
import 'widgets/playback_overlay.dart';
import 'widgets/player_controls.dart';
import 'widgets/player_empty_state.dart';
import 'widgets/video_surface.dart';

/// The video with floating controls that hide while it plays.
///
/// Keys: Space play/pause, M mute, Up/Down and Page Up/Page Down change
/// channel, Left/Right volume, F full screen, Esc exit.
class PlayerView extends ConsumerStatefulWidget {
  const PlayerView({super.key});

  @override
  ConsumerState<PlayerView> createState() => _PlayerViewState();
}

class _PlayerViewState extends ConsumerState<PlayerView> {
  static const _hideAfter = Duration(seconds: 3);

  final _focus = FocusNode(debugLabel: 'player');
  Timer? _hideTimer;
  Timer? _switcherTimer;
  bool _controlsVisible = true;
  bool _switcherVisible = false;

  /// Shows the controls, then hides them again after a while if the video
  /// is playing.
  void _showControls() {
    _hideTimer?.cancel();
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    _hideTimer = Timer(_hideAfter, () {
      if (mounted && ref.read(playerProvider).state.playing) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  VoidCallback _withControls(VoidCallback action) => () {
        action();
        _showControls();
      };

  /// Changes channel and shows the channel switcher for a moment.
  VoidCallback _switch(int step) => () {
        ref.read(playbackProvider.notifier).switchChannel(step);
        _switcherTimer?.cancel();
        setState(() => _switcherVisible = true);
        _switcherTimer = Timer(_hideAfter, () {
          if (mounted) setState(() => _switcherVisible = false);
        });
      };

  @override
  void dispose() {
    _hideTimer?.cancel();
    _switcherTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedChannelProvider, (_, next) {
      if (next != null) {
        _focus.requestFocus();
        _showControls();
      }
    });

    final playback = ref.watch(playbackProvider);
    if (playback.channel == null) return const PlayerEmptyState();

    final fullscreen = ref.watch(fullscreenProvider);
    final controller = ref.read(playbackProvider.notifier);
    final screen = ref.read(fullscreenProvider.notifier);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space):
            _withControls(controller.playOrPause),
        const SingleActivator(LogicalKeyboardKey.keyM):
            _withControls(controller.toggleMute),
        const SingleActivator(LogicalKeyboardKey.arrowUp): _switch(-1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): _switch(1),
        const SingleActivator(LogicalKeyboardKey.pageUp): _switch(-1),
        const SingleActivator(LogicalKeyboardKey.pageDown): _switch(1),
        const SingleActivator(LogicalKeyboardKey.arrowRight):
            _withControls(() => controller.changeVolume(5)),
        const SingleActivator(LogicalKeyboardKey.arrowLeft):
            _withControls(() => controller.changeVolume(-5)),
        const SingleActivator(LogicalKeyboardKey.keyF): screen.toggle,
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            screen.set(false),
      },
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        child: Listener(
          onPointerDown: (_) => _focus.requestFocus(),
          child: MouseRegion(
            onHover: (_) => _showControls(),
            cursor: fullscreen && !_controlsVisible
                ? SystemMouseCursors.none
                : MouseCursor.defer,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                // Themed frame; black only in full screen, like a cinema.
                color: fullscreen
                    ? const Color(0xFF000000)
                    : AppPalette.of(context).surface,
                borderRadius:
                    BorderRadius.circular(fullscreen ? 0 : AppRadius.panel),
                border: fullscreen
                    ? null
                    : Border.all(color: AppPalette.of(context).border),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const VideoSurface(),
                  const PlaybackOverlay(),
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: 16,
                    child: Center(
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: _switcherVisible ? 1 : 0,
                          duration: kAppTransition,
                          child: const ChannelSwitcher(),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      ignoring: !_controlsVisible,
                      child: AnimatedOpacity(
                        opacity: _controlsVisible ? 1 : 0,
                        duration: kAppTransition,
                        child: const PlayerControls(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
