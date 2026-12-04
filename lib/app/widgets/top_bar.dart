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
    final light = theme.brightness == Brightness.light;
    Color tint(Color brand) =>
        Color.alphaBlend(brand.withValues(alpha: 0.20), palette.background);
    return Container(
      height: height,
      decoration: BoxDecoration(
        // A light wash of the logo's blues in light mode.
        color: light ? null : palette.background,
        gradient: light
            ? LinearGradient(colors: [
                tint(AppColors.brand),
                tint(AppColors.brandLight),
              ])
            : null,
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
