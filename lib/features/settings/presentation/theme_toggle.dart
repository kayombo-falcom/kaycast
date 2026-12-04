import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import 'theme_mode_provider.dart';

/// Sun/moon button that switches between light and dark mode.
class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = FluentTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final palette = AppPalette.of(context);
    return Tooltip(
      message: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      // Same size and hover as the sidebar rows it sits beside.
      child: SizedBox.square(
        dimension: 44,
        child: IconButton(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed)
                    ? palette.surface.withValues(alpha: 0.5)
                    : palette.surface.withValues(alpha: 0)),
          ),
          icon: Icon(
            isDark ? WindowsIcons.brightness : WindowsIcons.quiet_hours,
            size: 16,
            color: palette.muted,
          ),
          onPressed: () =>
              ref.read(themeModeProvider.notifier).toggle(brightness),
        ),
      ),
    );
  }
}
