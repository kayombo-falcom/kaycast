import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:window_manager/window_manager.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  // The app draws its own title bar (see TopBar).
  final window = WindowManager.instance.getCurrent();
  window?.titleBarStyle = TitleBarStyle.hidden;
  // Small enough for a 1280x800 screen at 150% scaling.
  window?.minimumSize = const Size(640, 440).toNative();

  runApp(const ProviderScope(child: KayCastApp()));
}
