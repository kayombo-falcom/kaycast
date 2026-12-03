import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/message_view.dart';
import 'catalog_providers.dart';

class CountryPanel extends ConsumerWidget {
  const CountryPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typography = FluentTheme.of(context).typography;
    final countries = ref.watch(countriesProvider);
    final selected = ref.watch(selectedCountryProvider);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('KayCast', style: typography.title),
          const SizedBox(height: 24),
          Text('Country', style: typography.bodyStrong),
          const SizedBox(height: 8),
          countries.when(
            data: (list) => ComboBox<String>(
              isExpanded: true,
              placeholder: const Text('Choose a country'),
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
        ],
      ),
    );
  }
}
