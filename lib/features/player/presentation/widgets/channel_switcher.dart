import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/channel_logo.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../player_providers.dart';

/// The channels around the one playing, shown for a moment after Up or
/// Down so the user sees where they are in the list.
class ChannelSwitcher extends ConsumerWidget {
  const ChannelSwitcher({super.key});

  static const int _around = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(playbackProvider).channel;
    final list = ref.watch(channelsProvider).value ?? const [];
    final index = list.indexWhere((c) => c.id == current?.id);
    if (current == null || index < 0 || list.length < 2) {
      return const SizedBox.shrink();
    }

    final count = list.length < 2 * _around + 1 ? list.length : 2 * _around + 1;
    final first = index - count ~/ 2;
    final shown = [
      for (var i = 0; i < count; i++) list[(first + i) % list.length],
    ];

    return FluentTheme(
      data: AppTheme.dark,
      child: Builder(builder: (context) {
        final typography = FluentTheme.of(context).typography;
        return Container(
          width: 320,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xD9050B18),
            borderRadius: BorderRadius.circular(AppRadius.panel),
            border: Border.all(color: AppPalette.dark.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: Text('Up and Down to switch channel',
                    style: typography.caption
                        ?.copyWith(color: AppColors.accent)),
              ),
              for (final c in shown)
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: c.id == current.id
                        ? AppColors.brand.withValues(alpha: 0.35)
                        : null,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Row(
                    children: [
                      ChannelLogo(name: c.name, url: c.logoUrl),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: c.id == current.id
                              ? typography.bodyStrong
                              : typography.body,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
