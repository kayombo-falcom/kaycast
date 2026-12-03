import 'dart:async';

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../catalog/presentation/catalog_providers.dart';
import 'player_providers.dart';
import 'widgets/player_controls.dart';
import 'widgets/player_empty_state.dart';
import 'widgets/video_surface.dart';

/// The video with floating controls that hide while it plays.
///
/// Keys: Space play/pause, M mute, Up/Down volume, F full screen, Esc exit.
class PlayerView extends ConsumerStatefulWidget {
  const PlayerView({super.key});

  @override
  ConsumerState<PlayerView> createState() => _PlayerViewState();
}

class _PlayerViewState extends ConsumerState<PlayerView> {
  static const _hideControlsAfter = Duration(seconds: 3);

  final _focus = FocusNode(debugLabel: 'player');
  Timer? _hideTimer;
  bool _controlsVisible = true;

  /// Shows the controls, then hides them again after a while if the video
  /// is playing.
  void _showControls() {
    _hideTimer?.cancel();
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    _hideTimer = Timer(_hideControlsAfter, () {
      if (mounted && ref.read(playerProvider).state.playing) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  VoidCallback _withControls(VoidCallback action) => () {
        action();
        _showControls();
      };

  @override
  void dispose() {
    _hideTimer?.cancel();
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
        const SingleActivator(LogicalKeyboardKey.arrowUp):
            _withControls(() => controller.changeVolume(5)),
        const SingleActivator(LogicalKeyboardKey.arrowDown):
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
            child: Padding(
              padding: fullscreen ? EdgeInsets.zero : const EdgeInsets.all(20),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFF000000),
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
      ),
    );
  }
}
