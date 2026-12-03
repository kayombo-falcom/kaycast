import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/channel_logo.dart';
import '../../../shared/widgets/message_view.dart';
import 'catalog_providers.dart';

class ChannelList extends ConsumerWidget {
  const ChannelList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final country = ref.watch(selectedCountryProvider);
    final channels = ref.watch(channelsProvider);
    final selected = ref.watch(selectedChannelProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextBox(
            placeholder: 'Search channels',
            onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
          ),
        ),
        Expanded(
          child: country == null
              ? const MessageView('Choose a country to see its channels.')
              : channels.when(
                  data: (list) => list.isEmpty
                      ? const MessageView('No channels found.')
                      : ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, i) {
                            final c = list[i];
                            return ListTile.selectable(
                              leading:
                                  ChannelLogo(url: c.logoUrl, name: c.name),
                              title: Text(c.name),
                              subtitle: c.categories.isEmpty
                                  ? null
                                  : Text(c.categories.join(', ')),
                              selected: selected?.id == c.id,
                              onSelectionChange: (_) => ref
                                  .read(selectedChannelProvider.notifier)
                                  .select(c),
                            );
                          },
                        ),
                  loading: () =>
                      const MessageView.loading('Loading channels...'),
                  error: (e, _) => MessageView.error(
                    e.toString(),
                    onRetry: () => ref.invalidate(channelsProvider),
                  ),
                ),
        ),
      ],
    );
  }
}
