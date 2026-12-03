import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/message_view.dart';
import '../../../../shared/widgets/search_box.dart';
import '../../../../shared/widgets/selectable_row.dart';
import '../../../../shared/widgets/smooth_scroll_controller.dart';
import '../../../settings/presentation/theme_toggle.dart';
import '../catalog_providers.dart';
import 'country_code_badge.dart';
import 'refresh_button.dart';

/// Sidebar: searchable country list, with refresh and theme switch at the
/// bottom.
class CountryPanel extends ConsumerStatefulWidget {
  const CountryPanel({super.key});

  @override
  ConsumerState<CountryPanel> createState() => _CountryPanelState();
}

class _CountryPanelState extends ConsumerState<CountryPanel> {
  final _scroll = SmoothScrollController();
  String _query = '';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(countriesProvider);
    final selected = ref.watch(selectedCountryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: SearchBox(
            placeholder: 'Search countries',
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: countries.when(
            data: (list) {
              final shown = _query.isEmpty
                  ? list
                  : list
                      .where((c) => c.name.toLowerCase().contains(_query))
                      .toList();
              if (shown.isEmpty) {
                return const MessageView('No countries found.');
              }
              return ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                itemExtent: 40,
                itemCount: shown.length,
                itemBuilder: (context, i) {
                  final c = shown[i];
                  return SelectableRow(
                    leading: CountryCodeBadge(c.code),
                    title: c.name,
                    selected: c.code == selected,
                    onPressed: () => ref
                        .read(selectedCountryProvider.notifier)
                        .select(c.code),
                  );
                },
              );
            },
            loading: () => const MessageView.loading('Loading countries...'),
            error: (e, _) => MessageView.error(
              e.toString(),
              onRetry: () => ref.invalidate(countriesProvider),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppPalette.of(context).border),
            ),
          ),
          child: const Row(
            children: [RefreshButton(), SizedBox(width: 4), ThemeToggle()],
          ),
        ),
      ],
    );
  }
}
