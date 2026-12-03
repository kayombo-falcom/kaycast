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
    return Tooltip(
      message: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      child: IconButton(
        icon: Icon(
          isDark ? FluentIcons.sunny : FluentIcons.clear_night,
          size: 16,
          color: AppPalette.of(context).muted,
        ),
        onPressed: () =>
            ref.read(themeModeProvider.notifier).toggle(brightness),
      ),
    );
  }
}
