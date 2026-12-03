import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../app/widgets/top_bar.dart';
import '../catalog_providers.dart';

/// Downloads the latest channels now, then says whether it worked.
class RefreshButton extends ConsumerWidget {
  const RefreshButton({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    var ok = true;
    try {
      await ref.read(catalogRefreshProvider.notifier).run();
    } catch (_) {
      ok = false;
    }
    if (!context.mounted) return;
    await displayInfoBar(
      context,
      alignment: Alignment.topRight,
      builder: (context, close) => Padding(
        // Below the title bar, so it never covers the window buttons.
        padding: const EdgeInsets.only(top: TopBar.height),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: InfoBar(
            title: Text(ok ? 'Channels updated' : 'Could not refresh'),
            content: ok
                ? null
                : const Text('Check your internet connection. '
                    'Showing saved channels.'),
            severity: ok ? InfoBarSeverity.info : InfoBarSeverity.warning,
            onClose: close,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refreshing = ref.watch(catalogRefreshProvider);
    return Tooltip(
      message: 'Refresh channels',
      child: IconButton(
        icon: refreshing
            ? const SizedBox.square(
                dimension: 16,
                child: ProgressRing(strokeWidth: 2),
              )
            : Icon(FluentIcons.refresh,
                size: 16, color: AppPalette.of(context).muted),
        onPressed: refreshing ? null : () => _refresh(context, ref),
      ),
    );
  }
}
