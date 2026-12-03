import '../../../core/constants/api_constants.dart';
import '../domain/catalog_repository.dart';
import '../domain/entities.dart';
import 'catalog_local_source.dart';
import 'catalog_mapper.dart';
import 'iptv_org_api.dart';

/// Serves the catalog from the SQLite cache and keeps it fresh.
///
/// - First launch: downloads from iptv-org, saves to the cache.
/// - Later launches: opens instantly from the cache; if the cache is older
///   than [ApiConstants.cacheMaxAge], downloads a new copy in the background.
/// - Download fails but a cache exists: keeps using the cache.
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._api, this._local, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final IptvOrgApi _api;
  final CatalogLocalSource _local;
  final DateTime Function() _now;

  CatalogData? _data;
  Future<CatalogData>? _loading;
  Future<CatalogData>? _refreshing;

  Future<CatalogData> _load() {
    if (_data != null) return Future.value(_data);
    return _loading ??= _loadFirst().whenComplete(() => _loading = null);
  }

  Future<CatalogData> _loadFirst() async {
    final cached = await _local.load();
    if (cached == null) return refreshNow();

    _data = cached;
    final syncedAt = await _local.lastSyncedAt();
    if (syncedAt == null ||
        _now().difference(syncedAt) >= ApiConstants.cacheMaxAge) {
      // Background refresh: a failure keeps the cached copy.
      refreshNow().ignore();
    }
    return cached;
  }

  /// Downloads a fresh catalog, saves it, and serves it from now on.
  /// Throws if the download fails; the current data stays in use.
  Future<CatalogData> refreshNow() {
    return _refreshing ??= () async {
      final fresh = await _fetch();
      await _local.save(fresh, _now());
      _data = fresh;
      return fresh;
    }()
        .whenComplete(() => _refreshing = null);
  }

  Future<CatalogData> _fetch() async {
    final results = await Future.wait([
      _api.countries(),
      _api.channels(),
      _api.streams(),
      _api.logos(),
      _api.blocklist(),
    ]);
    return CatalogMapper.join(
      countries: results[0],
      channels: results[1],
      streams: results[2],
      logos: results[3],
      blocklist: results[4],
    );
  }

  @override
  Future<List<Country>> getCountries() async => (await _load()).countries;

  @override
  Future<List<Channel>> getChannels(String countryCode) async =>
      (await _load()).channelsByCountry[countryCode] ?? const [];

  @override
  Future<List<Channel>> allChannels() async => [
        for (final list in (await _load()).channelsByCountry.values) ...list,
      ];

  @override
  Future<void> refresh() => refreshNow();

  @override
  Future<DateTime?> lastUpdated() => _local.lastSyncedAt();
}
