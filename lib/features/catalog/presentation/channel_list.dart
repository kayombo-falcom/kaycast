import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/channel_logo.dart';
import '../../../shared/widgets/message_view.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import 'catalog_providers.dart';

class ChannelList extends ConsumerStatefulWidget {
  const ChannelList({super.key});

  @override
  ConsumerState<ChannelList> createState() => _ChannelListState();
}

class _ChannelListState extends ConsumerState<ChannelList> {
  final _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final country = ref.watch(selectedCountryProvider);
    final channels = ref.watch(channelsProvider);
    final selected = ref.watch(selectedChannelProvider);
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: TextBox(
            placeholder: 'Search channels',
            prefix: Padding(
              padding: const EdgeInsetsDirectional.only(start: 10),
              child: Icon(FluentIcons.search, size: 14, color: palette.muted),
            ),
            highlightColor: Colors.transparent,
            unfocusedColor: Colors.transparent,
            decoration: WidgetStateProperty.resolveWith(
              (states) => BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(AppRadius.control),
                border: Border.all(
                  color: states.contains(WidgetState.focused)
                      ? palette.muted
                      : palette.border,
                ),
              ),
            ),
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
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                          itemCount: list.length,
                          itemBuilder: (context, i) {
                            final c = list[i];
                            return ListTile.selectable(
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.control),
                              ),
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
