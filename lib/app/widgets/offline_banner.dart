import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/connection.dart';
import '../theme.dart';

/// Shown across the top while the internet is down. Saved channels,
/// favorites and settings keep working.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(connectionProvider);
    final typography = FluentTheme.of(context).typography;
    return AnimatedSize(
      duration: kAppTransition,
      curve: Curves.easeOutCubic,
      child: online
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.control),
                border:
                    Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(FluentIcons.plug_disconnected,
                      size: 16, color: AppColors.warning),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "You're offline. Showing your saved channel list; "
                      'channels play again when you reconnect.',
                      style: typography.body,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Button(
                    onPressed: ref.read(connectionProvider.notifier).check,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
    );
  }
}
