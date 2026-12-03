import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../catalog_providers.dart';

/// Selected country's name and how many channels match the search.
class ChannelListHeader extends ConsumerWidget {
  const ChannelListHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typography = FluentTheme.of(context).typography;
    final code = ref.watch(selectedCountryProvider);
    final country = ref
        .watch(countriesProvider)
        .value
        ?.where((c) => c.code == code)
        .firstOrNull;
    final count = ref.watch(channelsProvider).value?.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          country?.name ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: typography.subtitle,
        ),
        Text(
          count == null ? ' ' : '$count channels',
          style:
              typography.caption?.copyWith(color: AppPalette.of(context).muted),
        ),
      ],
    );
  }
}
