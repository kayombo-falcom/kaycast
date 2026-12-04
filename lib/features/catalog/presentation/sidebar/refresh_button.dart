import 'dart:async';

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
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ResultToast(ok: ok, onClosed: () => entry.remove()),
    );
    Overlay.of(context).insert(entry);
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
            : Icon(WindowsIcons.refresh,
                size: 16, color: AppPalette.of(context).muted),
        onPressed: refreshing ? null : () => _refresh(context, ref),
      ),
    );
  }
}

/// Says whether the refresh worked, below the title bar so it never covers
/// the window buttons. Solid, with a soft shadow, and slides away after a
/// few seconds.
class _ResultToast extends StatefulWidget {
  const _ResultToast({required this.ok, required this.onClosed});

  final bool ok;
  final VoidCallback onClosed;

  @override
  State<_ResultToast> createState() => _ResultToastState();
}

class _ResultToastState extends State<_ResultToast> {
  bool _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _shown = true);
      _timer = Timer(const Duration(seconds: 3), _close);
    });
  }

  void _close() {
    _timer?.cancel();
    if (mounted && _shown) setState(() => _shown = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final resources = FluentTheme.of(context).resources;
    final ok = widget.ok;
    return Positioned(
      top: TopBar.height + 12,
      right: 16,
      child: AnimatedSlide(
        duration: kAppTransition,
        curve: Curves.easeOut,
        offset: _shown ? Offset.zero : const Offset(0, -0.2),
        child: AnimatedOpacity(
          duration: kAppTransition,
          opacity: _shown ? 1 : 0,
          onEnd: () {
            if (!_shown) widget.onClosed();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: InfoBar(
              title: Text(ok ? 'Channels updated' : 'Could not refresh'),
              content: ok
                  ? null
                  : const Text('Check your internet connection. '
                      'Showing saved channels.'),
              severity: ok ? InfoBarSeverity.info : InfoBarSeverity.warning,
              onClose: _close,
              style: InfoBarThemeData(
                decoration: (_) => BoxDecoration(
                  // Solid, so nothing behind shows through.
                  color: Color.alphaBlend(
                    ok
                        ? resources.systemFillColorAttentionBackground
                        : resources.systemFillColorCautionBackground,
                    palette.background,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(color: palette.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x29000000),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
