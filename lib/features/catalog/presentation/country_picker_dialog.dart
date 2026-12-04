import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme.dart';
import '../../../core/constants/regions.dart';
import '../../../shared/widgets/filter_chip.dart';
import '../../../shared/widgets/message_view.dart';
import '../../../shared/widgets/search_box.dart';
import '../../../shared/widgets/selectable_row.dart';
import '../../../shared/widgets/smooth_scroll_controller.dart';
import '../../library/presentation/library_providers.dart';
import '../domain/entities.dart';
import 'catalog_providers.dart';
import 'sidebar/country_code_badge.dart';

/// Opens the country picker. Choosing a country shows its
/// channels on Home. With [home], it sets the home country instead.
Future<void> showCountryPicker(BuildContext context, {bool home = false}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _CountryPickerDialog(home: home),
    );

class _CountryPickerDialog extends StatelessWidget {
  const _CountryPickerDialog({required this.home});

  final bool home;

  @override
  Widget build(BuildContext context) {
    final height = (MediaQuery.sizeOf(context).height - 240).clamp(200, 480);
    return ContentDialog(
      title: Text(home ? 'Choose your home country' : 'Choose a country'),
      constraints: const BoxConstraints(maxWidth: 720),
      content: SizedBox(height: height.toDouble(), child: _Picker(home: home)),
      actions: [
        Button(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _Picker extends ConsumerStatefulWidget {
  const _Picker({required this.home});

  final bool home;

  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  final _scroll = SmoothScrollController();
  String _query = '';
  String? _region;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<Country> _filter(List<Country> all) {
    final q = _query.trim().toLowerCase();
    return all
        .where((c) =>
            (_region == null || countryRegions[c.code] == _region) &&
            (q.isEmpty ||
                c.name.toLowerCase().contains(q) ||
                c.code.toLowerCase() == q))
        .toList();
  }

  void _choose(Country country) {
    if (widget.home) {
      ref.read(homeCountryProvider.notifier).set(country.code);
    } else {
      ref.read(selectedCountryProvider.notifier).select(country.code);
      ref.read(currentViewProvider.notifier).show(AppView.home);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(countriesProvider);
    final pinned = ref.watch(pinnedCountriesProvider).value ?? const [];
    final selected =
        ref.watch(widget.home ? homeCountryProvider : selectedCountryProvider);
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchBox(
          autofocus: true,
          placeholder: 'Type a country name or code, like Tanzania or TZ',
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: (_) {
            final first = _filter(countries.value ?? const []).firstOrNull;
            if (first != null) _choose(first);
          },
        ),
        const SizedBox(height: 12),
        FilterChipRow(children: [
          for (final region in [null, ...regionNames])
            FilterChip(
              label: region ?? 'All regions',
              selected: _region == region,
              onPressed: () => setState(() => _region = region),
            ),
        ]),
        const SizedBox(height: 12),
        if (!widget.home)
          SizedBox(
            height: 44,
            child: SelectableRow(
              leading: Icon(WindowsIcons.globe, size: 16, color: palette.muted),
              title: 'Worldwide',
              subtitle: 'Suggested channels from every country',
              selected: selected == null,
              onPressed: () {
                ref.read(selectedCountryProvider.notifier).clear();
                ref.read(currentViewProvider.notifier).show(AppView.home);
                Navigator.of(context).pop();
              },
            ),
          ),
        Expanded(
          child: countries.when(
            loading: () => const MessageView.loading('Loading countries...'),
            error: (e, _) => MessageView.error(
              e.toString(),
              onRetry: () => ref.invalidate(countriesProvider),
            ),
            data: (all) {
              final shown = _filter(all);
              if (shown.isEmpty) {
                return const MessageView(
                    'No country matches. Check the spelling or choose '
                    'All regions.');
              }
              // Letter headings between the countries, A to Z.
              final items = <Object>[];
              String? letter;
              for (final c in shown) {
                final first = c.name.characters.first.toUpperCase();
                if (first != letter) items.add(letter = first);
                items.add(c);
              }
              return ListView.builder(
                controller: _scroll,
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  if (item is String) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(10, 12, 10, 4),
                      child: Text(item,
                          style: typography.bodyStrong
                              ?.copyWith(color: palette.highlight)),
                    );
                  }
                  final c = item as Country;
                  final isPinned = pinned.contains(c.code);
                  return SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        Expanded(
                          child: SelectableRow(
                            leading: CountryCodeBadge(c.code),
                            title: c.name,
                            subtitle: countryRegions[c.code],
                            selected: c.code == selected,
                            onPressed: () => _choose(c),
                          ),
                        ),
                        Tooltip(
                          message: isPinned
                              ? 'Unpin from the sidebar'
                              : 'Pin to the sidebar',
                          child: IconButton(
                            icon: Icon(
                              isPinned
                                  ? WindowsIcons.pinned_fill
                                  : WindowsIcons.pinned,
                              size: 14,
                              color:
                                  isPinned ? palette.highlight : palette.muted,
                            ),
                            onPressed: () => ref
                                .read(pinnedCountriesProvider.notifier)
                                .toggle(c.code),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
