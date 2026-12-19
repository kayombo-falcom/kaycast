import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../library/presentation/library_providers.dart';
import '../../usage/presentation/usage_providers.dart';

/// Every category in [channels], most common first.
List<String> topCategories(List<Channel> channels) {
  final counts = <String, int>{};
  for (final c in channels) {
    for (final category in c.categories) {
      counts[category] = (counts[category] ?? 0) + 1;
    }
  }
  final sorted = counts.keys.toList()
    ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  return sorted;
}

/// Names people search for, where the iptv-org id reads differently.
const _categoryNames = {'animation': 'Cartoons'};

/// iptv-org category ids are lower case, for example `news`.
String categoryLabel(String id) =>
    _categoryNames[id] ??
    (id.isEmpty ? id : id[0].toUpperCase() + id.substring(1));

class SearchOptions {
  const SearchOptions({
    this.query = '',
    this.allCountries = true,
    this.category,
    this.workingOnly = true,
  });

  final String query;

  /// False: only the selected country.
  final bool allCountries;
  final String? category;

  /// Hide channels found offline.
  final bool workingOnly;

  SearchOptions copyWith({
    String? query,
    bool? allCountries,
    String? Function()? category,
    bool? workingOnly,
  }) =>
      SearchOptions(
        query: query ?? this.query,
        allCountries: allCountries ?? this.allCountries,
        category: category == null ? this.category : category(),
        workingOnly: workingOnly ?? this.workingOnly,
      );
}

class SearchOptionsNotifier extends Notifier<SearchOptions> {
  @override
  SearchOptions build() => const SearchOptions();

  void update(SearchOptions options) => _set(options);

  /// Opens Search with [query] already typed, for example from Home.
  void start(String query, {required bool allCountries}) =>
      _set(state.copyWith(query: query, allCountries: allCountries));

  /// Counts a search once, when typing starts; never what was typed.
  void _set(SearchOptions next) {
    if (state.query.trim().isEmpty && next.query.trim().isNotEmpty) {
      ref.read(usageProvider).track('search_used');
    }
    state = next;
  }
}

final searchOptionsProvider =
    NotifierProvider<SearchOptionsNotifier, SearchOptions>(
        SearchOptionsNotifier.new);

/// Search results for one country.
class SearchGroup {
  const SearchGroup(this.country, this.channels);

  final Country country;
  final List<Channel> channels;
}

/// Channels matching the search, grouped by country: the selected country
/// first, then the countries with the most matches. Empty until something
/// is typed or a category is chosen.
final searchResultsProvider = FutureProvider<List<SearchGroup>>((ref) async {
  final options = ref.watch(searchOptionsProvider);
  final query = options.query.trim().toLowerCase();
  if (query.isEmpty && options.category == null) return const [];

  final channels = await ref.watch(allChannelsProvider.future);
  final countries = {
    for (final c in await ref.watch(countriesProvider.future)) c.code: c,
  };
  final offline = ref.watch(offlineChannelsProvider).value ?? const {};
  final home = ref.watch(selectedCountryProvider);

  final byCountry = <String, List<Channel>>{};
  for (final c in channels.values) {
    if (!options.allCountries && home != null && c.countryCode != home) {
      continue;
    }
    if (options.category != null && !c.categories.contains(options.category)) {
      continue;
    }
    if (options.workingOnly && offline.containsKey(c.id)) continue;
    final countryName = countries[c.countryCode]?.name.toLowerCase() ?? '';
    if (query.isNotEmpty &&
        !c.name.toLowerCase().contains(query) &&
        !c.categories.any((cat) =>
            cat.contains(query) ||
            categoryLabel(cat).toLowerCase().contains(query)) &&
        !countryName.contains(query)) {
      continue;
    }
    byCountry.putIfAbsent(c.countryCode, () => []).add(c);
  }

  final groups = [
    for (final entry in byCountry.entries)
      if (countries[entry.key] != null)
        SearchGroup(
            countries[entry.key]!,
            entry.value
              ..sort((a, b) =>
                  a.name.toLowerCase().compareTo(b.name.toLowerCase()))),
  ];
  groups.sort((a, b) {
    if (a.country.code == home) return -1;
    if (b.country.code == home) return 1;
    return b.channels.length.compareTo(a.channels.length);
  });
  return groups;
});
