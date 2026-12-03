import 'package:fluent_ui/fluent_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../theme.dart';

/// The window's title bar: app name on the left (drag to move the window),
/// minimise, maximise and close on the right.
class TopBar extends StatelessWidget {
  const TopBar({super.key});

  static const double height = 40;

  @override
  Widget build(BuildContext context) {
    final theme = FluentTheme.of(context);
    final palette = AppPalette.of(context);
    return Container(
      height: height,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: WindowCaption(
        brightness: theme.brightness,
        backgroundColor: palette.background,
        title: Row(
          children: [
            Icon(FluentIcons.t_v_monitor, size: 16, color: palette.muted),
            const SizedBox(width: 8),
            Text('KayCast', style: theme.typography.bodyStrong),
          ],
        ),
      ),
    );
  }
}
