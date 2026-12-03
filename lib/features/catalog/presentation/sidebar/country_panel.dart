import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../app/theme_mode.dart';
import '../../../shared/widgets/message_view.dart';
import 'catalog_providers.dart';

class CountryPanel extends ConsumerWidget {
  const CountryPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = FluentTheme.of(context);
    final typography = theme.typography;
    final palette = AppPalette.of(context);
    final countries = ref.watch(countriesProvider);
    final selected = ref.watch(selectedCountryProvider);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(FluentIcons.t_v_monitor, size: 20, color: palette.muted),
              const SizedBox(width: 10),
              Text('KayCast', style: typography.subtitle),
            ],
          ),
          const SizedBox(height: 32),
          Text('Country',
              style: typography.caption?.copyWith(color: palette.muted)),
          const SizedBox(height: 8),
          countries.when(
            data: (list) => ComboBox<String>(
              isExpanded: true,
              popupColor: palette.surface,
              elevation: 2,
              icon: const Icon(FluentIcons.chevron_down),
              iconSize: 10,
              iconEnabledColor: palette.muted,
              placeholder: Text('Choose a country',
                  style: TextStyle(color: palette.muted)),
              value: selected,
              items: [
                for (final c in list)
                  ComboBoxItem<String>(
                    value: c.code,
                    child: Text('${c.flag}  ${c.name}'),
                  ),
              ],
              onChanged: (code) {
                if (code != null) {
                  ref.read(selectedCountryProvider.notifier).select(code);
                }
              },
            ),
            loading: () => const MessageView.loading('Loading countries...'),
            error: (e, _) => MessageView.error(
              e.toString(),
              onRetry: () => ref.invalidate(countriesProvider),
            ),
          ),
          const Spacer(),
          Tooltip(
            message: theme.brightness == Brightness.dark
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            child: IconButton(
              icon: Icon(
                theme.brightness == Brightness.dark
                    ? FluentIcons.sunny
                    : FluentIcons.clear_night,
                size: 16,
                color: palette.muted,
              ),
              onPressed: () =>
                  ref.read(themeModeProvider.notifier).toggle(theme.brightness),
            ),
          ),
        ],
      ),
    );
  }
}
