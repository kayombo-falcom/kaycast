import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/core/database/app_database.dart';
import 'package:kaycast/core/errors/failure.dart';
import 'package:kaycast/features/catalog/data/catalog_local_source.dart';
import 'package:kaycast/features/catalog/data/catalog_repository_impl.dart';
import 'package:kaycast/features/catalog/data/iptv_org_api.dart';

/// Serves fixed lists instead of downloading. [channelName] changes the
/// channel's name so tests can tell a fresh download from the cache.
class FakeApi extends IptvOrgApi {
  FakeApi() : super(Dio());

  String channelName = 'Good TV';
  bool offline = false;
  int downloads = 0;

  Future<List<Map<String, dynamic>>> _serve(
      List<Map<String, dynamic>> data) async {
    if (offline) throw const Failure('offline');
    return data;
  }

  @override
  Future<List<Map<String, dynamic>>> countries() {
    downloads++;
    return _serve([
      {'code': 'TZ', 'name': 'Tanzania', 'flag': 'TZ'},
    ]);
  }

  @override
  Future<List<Map<String, dynamic>>> channels() => _serve([
        {
          'id': 'Good.tz',
          'name': channelName,
          'country': 'TZ',
          'categories': ['news', 'general'],
        },
      ]);

  @override
  Future<List<Map<String, dynamic>>> streams() => _serve([
        {'channel': 'Good.tz', 'url': 'https://a/low.m3u8', 'quality': '480p'},
        {
          'channel': 'Good.tz',
          'url': 'https://a/high.m3u8',
          'quality': '1080p',
          'referrer': 'https://r/',
        },
      ]);

  @override
  Future<List<Map<String, dynamic>>> logos() => _serve([
        {'channel': 'Good.tz', 'url': 'https://a/logo.png'},
      ]);

  @override
  Future<List<Map<String, dynamic>>> blocklist() => _serve(const []);
}

void main() {
  late AppDatabase db;
  late CatalogLocalSource local;
  late FakeApi api;
  var now = DateTime(2026, 12, 3, 12);

  CatalogRepositoryImpl newRepo() =>
      CatalogRepositoryImpl(api, local, now: () => now);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = CatalogLocalSource(db);
    api = FakeApi();
    now = DateTime(2026, 12, 3, 12);
  });

  tearDown(() => db.close());

  test('first launch downloads and saves to the cache', () async {
    final channels = await newRepo().getChannels('TZ');

    expect(channels.single.name, 'Good TV');
    expect(api.downloads, 1);
    expect(await local.lastSyncedAt(), now);
  });

  test('the cache keeps every field and the stream order', () async {
    await newRepo().getCountries();
    final cached = (await local.load())!;

    final country = cached.countries.single;
    expect(
        [country.code, country.name, country.flag], ['TZ', 'Tanzania', 'TZ']);
    final channel = cached.channelsByCountry['TZ']!.single;
    expect(channel.categories, ['news', 'general']);
    expect(channel.logoUrl, 'https://a/logo.png');
    expect(channel.streams.map((s) => s.url),
        ['https://a/high.m3u8', 'https://a/low.m3u8']);
    expect(channel.streams.first.referrer, 'https://r/');
  });

  test('a fresh cache opens without downloading', () async {
    await newRepo().getCountries();
    api.channelName = 'Renamed';
    now = now.add(const Duration(hours: 23));

    final channels = await newRepo().getChannels('TZ');

    expect(channels.single.name, 'Good TV');
    expect(api.downloads, 1);
  });

  test('an old cache opens at once and refreshes in the background', () async {
    await newRepo().getCountries();
    api.channelName = 'Renamed';
    now = now.add(const Duration(hours: 25));

    final repo = newRepo();
    expect((await repo.getChannels('TZ')).single.name, 'Good TV');

    await pumpEventQueue();
    expect(api.downloads, 2);
    expect((await repo.getChannels('TZ')).single.name, 'Renamed');
    expect(await local.lastSyncedAt(), now);
  });

  test('offline with a cache keeps using the cache', () async {
    await newRepo().getCountries();
    api.offline = true;
    now = now.add(const Duration(days: 3));

    final repo = newRepo();
    expect((await repo.getChannels('TZ')).single.name, 'Good TV');
    await pumpEventQueue();
    expect((await repo.getChannels('TZ')).single.name, 'Good TV');
  });

  test('offline on first launch reports the error', () async {
    api.offline = true;
    await expectLater(newRepo().getCountries(), throwsA(isA<Failure>()));
  });

  test('refresh downloads now and replaces the data', () async {
    final repo = newRepo();
    await repo.getCountries();
    api.channelName = 'Renamed';

    await repo.refresh();

    expect((await repo.getChannels('TZ')).single.name, 'Renamed');
  });
}
