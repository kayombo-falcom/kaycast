import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/features/catalog/data/catalog_mapper.dart';
import 'package:kaycast/features/catalog/domain/entities.dart';

void main() {
  group('CatalogMapper.join', () {
    final data = CatalogMapper.join(
      countries: [
        {'code': 'TZ', 'name': 'Tanzania', 'flag': '🇹🇿'},
        {'code': 'KE', 'name': 'Kenya', 'flag': '🇰🇪'},
      ],
      channels: [
        {
          'id': 'Good.tz',
          'name': 'Good TV',
          'country': 'TZ',
          'categories': ['news']
        },
        {'id': 'Adult.tz', 'name': 'Adult', 'country': 'TZ', 'is_nsfw': true},
        {
          'id': 'Closed.tz',
          'name': 'Closed',
          'country': 'TZ',
          'closed': '2020-01-01'
        },
        {'id': 'Blocked.tz', 'name': 'Blocked', 'country': 'TZ'},
        {'id': 'NoStream.tz', 'name': 'No Stream', 'country': 'TZ'},
      ],
      streams: [
        {'channel': 'Good.tz', 'url': 'https://a/low.m3u8', 'quality': '480p'},
        {
          'channel': 'Good.tz',
          'url': 'https://a/high.m3u8',
          'quality': '1080p'
        },
        {'channel': 'Adult.tz', 'url': 'https://a/x.m3u8'},
        {'channel': 'Closed.tz', 'url': 'https://a/y.m3u8'},
        {'channel': 'Blocked.tz', 'url': 'https://a/z.m3u8'},
      ],
      logos: [
        {'channel': 'Good.tz', 'url': 'https://a/logo.png'},
      ],
      blocklist: [
        {'channel': 'Blocked.tz', 'reason': 'dmca'},
      ],
    );

    test('keeps only playable, allowed channels', () {
      final channels = data.channelsByCountry['TZ']!;
      expect(channels.map((c) => c.id), ['Good.tz']);
    });

    test('lists only countries that have channels', () {
      expect(data.countries.map((c) => c.code), ['TZ']);
    });

    test('orders streams best quality first and attaches the logo', () {
      final good = data.channelsByCountry['TZ']!.single;
      expect(good.streams.first.url, 'https://a/high.m3u8');
      expect(good.logoUrl, 'https://a/logo.png');
    });
  });

  group('StreamSource', () {
    test('builds headers only when values exist', () {
      const s = StreamSource(url: 'u', referrer: 'https://r/', userAgent: '');
      expect(s.httpHeaders, {'Referer': 'https://r/'});
    });

    test('ranks unknown quality as 0', () {
      expect(const StreamSource(url: 'u').qualityRank, 0);
      expect(const StreamSource(url: 'u', quality: '720p').qualityRank, 720);
    });
  });
}
