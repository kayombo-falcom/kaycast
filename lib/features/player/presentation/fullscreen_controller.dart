import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'player_providers.dart';

/// Puts the window in and out of full screen.
class FullscreenController extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => set(!state);

  /// How long Windows takes to finish entering or leaving full screen.
  static const Duration _settle = Duration(milliseconds: 300);

  void set(bool value) {
    if (value == state) return;
    WindowManager.instance.getCurrent()?.isFullScreen = value;
    state = value;
    Future.delayed(
        _settle, () => rebuildVideoOutput(ref.read(videoControllerProvider)));
  }
}
