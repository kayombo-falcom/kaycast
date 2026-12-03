import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

/// Puts the window in and out of full screen.
class FullscreenController extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => set(!state);

  void set(bool value) {
    if (value == state) return;
    WindowManager.instance.getCurrent()?.isFullScreen = value;
    state = value;
  }
}
