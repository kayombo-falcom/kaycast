import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../player_providers.dart';

class FullscreenButton extends ConsumerWidget {
  const FullscreenButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullscreen = ref.watch(fullscreenProvider);
    return Tooltip(
      message: fullscreen ? 'Exit full screen (Esc)' : 'Full screen (F)',
      child: IconButton(
        icon: Icon(
          fullscreen ? WindowsIcons.back_to_window : WindowsIcons.full_screen,
          size: 16,
        ),
        onPressed: ref.read(fullscreenProvider.notifier).toggle,
      ),
    );
  }
}
