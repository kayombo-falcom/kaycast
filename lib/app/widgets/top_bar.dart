import 'package:fluent_ui/fluent_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../../shared/widgets/app_logo.dart';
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
        // A light wash of logo blue in light mode.
        color: theme.brightness == Brightness.light
            ? Color.alphaBlend(
                AppColors.brand.withValues(alpha: 0.18), palette.background)
            : palette.background,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: WindowCaption(
        brightness: theme.brightness,
        backgroundColor: Colors.transparent,
        title: Row(
          children: [
            const AppLogo(size: 18),
            const SizedBox(width: 8),
            Text('KayCast', style: theme.typography.bodyStrong),
          ],
        ),
      ),
    );
  }
}
