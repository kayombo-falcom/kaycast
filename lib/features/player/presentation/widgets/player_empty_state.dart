import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/navigation.dart';
import '../../../../shared/widgets/empty_state.dart';

/// Shown before a channel is picked: what to do next.
class PlayerEmptyState extends ConsumerWidget {
  const PlayerEmptyState({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EmptyState(
      icon: WindowsIcons.t_v_monitor,
      title: 'Nothing playing',
      message: 'Pick a channel and it starts here.',
      actionLabel: 'Browse channels',
      onAction: () => ref.read(currentViewProvider.notifier).show(AppView.home),
    );
  }
}
