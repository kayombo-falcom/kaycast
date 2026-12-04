import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/network/connection.dart';
import '../../../core/network/dio_client.dart';
import '../../library/presentation/library_providers.dart';
import '../data/catalog_local_source.dart';
import '../data/catalog_repository_impl.dart';
import '../data/iptv_org_api.dart';
import '../domain/catalog_repository.dart';
import '../domain/entities.dart';

final dioProvider = Provider<Dio>((ref) => createDio());

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepositoryImpl(
    IptvOrgApi(ref.watch(dioProvider)),
    CatalogLocalSource(ref.watch(appDatabaseProvider)),
  ),
);

final countriesProvider = FutureProvider<List<Country>>(
  (ref) => ref.watch(catalogRepositoryProvider).getCountries(),
);

/// Every playable channel, for search and for finding favorites and history
/// by id.
final allChannelsProvider = FutureProvider<Map<String, Channel>>((ref) async {
  final channels = await ref.watch(catalogRepositoryProvider).allChannels();
  return {for (final c in channels) c.id: c};
});

/// Downloads the latest channel data on request. The state is true while
/// a refresh is running.
class CatalogRefresh extends Notifier<bool> {
  @override
  bool build() => false;

  /// Throws if the download fails; the saved data stays in use.
  Future<void> run() async {
    if (state) return;
    state = true;
    try {
      await ref.read(catalogRepositoryProvider).refresh();
      ref.invalidate(countriesProvider);
      ref.invalidate(channelsProvider);
      ref.invalidate(allChannelsProvider);
      ref.invalidate(lastUpdatedProvider);
    } catch (_) {
      ref.read(connectionProvider.notifier).check();
      rethrow;
    } finally {
      state = false;
    }
  }
}

final catalogRefreshProvider =
    NotifierProvider<CatalogRefresh, bool>(CatalogRefresh.new);

/// When the channel list was last downloaded.
final lastUpdatedProvider = FutureProvider<DateTime?>(
  (ref) => ref.watch(catalogRepositoryProvider).lastUpdated(),
);

/// The country being browsed, or null for suggestions from every country.
/// Watching a channel switches it to the channel's country.
class SelectedCountry extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String code) => _set(code);

  /// Back to suggestions from every country.
  void clear() => _set(null);

  void _set(String? code) {
    if (code == state) return;
    state = code;
    ref.read(searchQueryProvider.notifier).set('');
  }
}

final selectedCountryProvider =
    NotifierProvider<SelectedCountry, String?>(SelectedCountry.new);

/// The country KayCast opens with. Only the user changes it, on first run
/// or in Settings; browsing other countries leaves it as it is.
class HomeCountry extends Notifier<String?> {
  static const String settingKey = 'country';

  @override
  String? build() => null;

  /// Opens the saved home country at launch.
  void restore(String code) {
    state = code;
    ref.read(selectedCountryProvider.notifier).select(code);
  }

  void set(String code) {
    restore(code);
    ref.read(libraryStoreProvider).setSetting(settingKey, code);
  }
}

final homeCountryProvider =
    NotifierProvider<HomeCountry, String?>(HomeCountry.new);

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final searchQueryProvider =
    NotifierProvider<SearchQuery, String>(SearchQuery.new);

/// Channels of the selected country, filtered by the search box. Channels
/// found offline go to the end.
final channelsProvider = FutureProvider<List<Channel>>((ref) async {
  final code = ref.watch(selectedCountryProvider);
  if (code == null) return const [];
  final all = await ref.watch(catalogRepositoryProvider).getChannels(code);
  final offline = ref.watch(offlineChannelsProvider).value ?? const {};
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final shown = query.isEmpty
      ? all
      : all.where((c) => c.name.toLowerCase().contains(query)).toList();
  return [
    ...shown.where((c) => !offline.containsKey(c.id)),
    ...shown.where((c) => offline.containsKey(c.id)),
  ];
});

class SelectedChannel extends Notifier<Channel?> {
  @override
  Channel? build() => null;

  void select(Channel channel) => state = channel;

  /// Stops playback.
  void clear() => state = null;
}

final selectedChannelProvider =
    NotifierProvider<SelectedChannel, Channel?>(SelectedChannel.new);
