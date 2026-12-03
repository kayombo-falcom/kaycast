import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/navigation.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../../../catalog/presentation/country_picker_dialog.dart';

/// Shown before a channel is picked: what to do next.
class PlayerEmptyState extends ConsumerWidget {
  const PlayerEmptyState({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasCountry = ref.watch(selectedCountryProvider) != null;
    return EmptyState(
      icon: FluentIcons.t_v_monitor,
      title: 'Nothing playing',
      message: hasCountry
          ? 'Pick a channel and it starts here.'
          : 'Choose a country to see its live channels.',
      actionLabel: hasCountry ? 'Browse channels' : 'Choose a country',
      onAction: hasCountry
          ? () => ref.read(currentViewProvider.notifier).show(AppView.home)
          : () => showCountryPicker(context),
    );
  }
}
