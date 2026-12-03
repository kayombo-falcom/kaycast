import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/network/dio_client.dart';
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
    } finally {
      state = false;
    }
  }
}

final catalogRefreshProvider =
    NotifierProvider<CatalogRefresh, bool>(CatalogRefresh.new);

class SelectedCountry extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String code) => state = code;
}

final selectedCountryProvider =
    NotifierProvider<SelectedCountry, String?>(SelectedCountry.new);

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final searchQueryProvider =
    NotifierProvider<SearchQuery, String>(SearchQuery.new);

/// Channels of the selected country, filtered by the search box.
final channelsProvider = FutureProvider<List<Channel>>((ref) async {
  final code = ref.watch(selectedCountryProvider);
  if (code == null) return const [];
  final all = await ref.watch(catalogRepositoryProvider).getChannels(code);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  if (query.isEmpty) return all;
  return all.where((c) => c.name.toLowerCase().contains(query)).toList();
});

class SelectedChannel extends Notifier<Channel?> {
  @override
  Channel? build() => null;

  void select(Channel channel) => state = channel;
}

final selectedChannelProvider =
    NotifierProvider<SelectedChannel, Channel?>(SelectedChannel.new);
