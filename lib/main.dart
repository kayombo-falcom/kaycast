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
  window?.minimumSize = const Size(960, 600).toNative();

  runApp(const ProviderScope(child: KayCastApp()));
}
