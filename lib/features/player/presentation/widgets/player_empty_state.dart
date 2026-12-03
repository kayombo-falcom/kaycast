import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../catalog/presentation/catalog_providers.dart';

/// Shown before a channel is picked: a quiet hint for the next step.
class PlayerEmptyState extends ConsumerWidget {
  const PlayerEmptyState({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final hasCountry = ref.watch(selectedCountryProvider) != null;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: palette.surface,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            ),
            child:
                Icon(FluentIcons.t_v_monitor, size: 26, color: palette.muted),
          ),
          const SizedBox(height: 16),
          Text('Nothing playing', style: typography.subtitle),
          const SizedBox(height: 6),
          Text(
            hasCountry
                ? 'Pick a channel to start watching.'
                : 'Choose a country to see its channels.',
            style: typography.body?.copyWith(color: palette.muted),
          ),
        ],
      ),
    );
  }
}
