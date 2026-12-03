import '../domain/catalog_repository.dart';
import '../domain/entities.dart';
import 'catalog_mapper.dart';
import 'iptv_org_api.dart';

/// Loads the iptv-org lists once, joins them, and keeps them in memory.
///
/// TODO(cache): save the joined result in SQLite (drift) and refresh it in
/// the background every 24 hours, as described in the project plan.
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._api);

  final IptvOrgApi _api;
  CatalogData? _data;
  Future<CatalogData>? _loading;

  Future<CatalogData> _load() {
    if (_data != null) return Future.value(_data);
    return _loading ??= _fetch().then((data) {
      _data = data;
      return data;
    }).whenComplete(() => _loading = null);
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
}
