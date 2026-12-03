import '../domain/entities.dart';

/// The joined, filtered catalog.
class CatalogData {
  const CatalogData({required this.countries, required this.channelsByCountry});

  final List<Country> countries;
  final Map<String, List<Channel>> channelsByCountry;
}

/// Turns the raw iptv-org JSON lists into [CatalogData].
///
/// Rules: drop NSFW, closed and blocklisted channels; keep only channels
/// with at least one stream; order streams best quality first.
class CatalogMapper {
  const CatalogMapper._();

  static CatalogData join({
    required List<Map<String, dynamic>> countries,
    required List<Map<String, dynamic>> channels,
    required List<Map<String, dynamic>> streams,
    required List<Map<String, dynamic>> logos,
    required List<Map<String, dynamic>> blocklist,
  }) {
    final blocked = {
      for (final b in blocklist)
        if (b['channel'] is String) b['channel'] as String,
    };

    final streamsByChannel = <String, List<StreamSource>>{};
    for (final s in streams) {
      final id = s['channel'];
      final url = s['url'];
      if (id is! String || url is! String) continue;
      streamsByChannel.putIfAbsent(id, () => []).add(StreamSource(
            url: url,
            referrer: s['referrer'] as String?,
            userAgent: s['user_agent'] as String?,
            quality: s['quality'] as String?,
          ));
    }
    for (final list in streamsByChannel.values) {
      list.sort((a, b) => b.qualityRank.compareTo(a.qualityRank));
    }

    final logoByChannel = <String, String>{};
    for (final l in logos) {
      final id = l['channel'];
      final url = l['url'];
      if (id is String && url is String) {
        logoByChannel.putIfAbsent(id, () => url);
      }
    }

    final byCountry = <String, List<Channel>>{};
    for (final c in channels) {
      final id = c['id'];
      final country = c['country'];
      if (id is! String || country is! String) continue;
      if (c['is_nsfw'] == true || c['closed'] != null || blocked.contains(id)) {
        continue;
      }
      final channelStreams = streamsByChannel[id];
      if (channelStreams == null || channelStreams.isEmpty) continue;

      byCountry.putIfAbsent(country, () => []).add(Channel(
            id: id,
            name: (c['name'] as String?) ?? id,
            countryCode: country,
            categories: ((c['categories'] as List?) ?? const [])
                .whereType<String>()
                .toList(),
            streams: channelStreams,
            logoUrl: logoByChannel[id],
          ));
    }
    for (final list in byCountry.values) {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    final countryList = [
      for (final c in countries)
        if (c['code'] is String && byCountry.containsKey(c['code']))
          Country(
            code: c['code'] as String,
            name: (c['name'] as String?) ?? c['code'] as String,
            flag: (c['flag'] as String?) ?? '',
          ),
    ]..sort((a, b) => a.name.compareTo(b.name));

    return CatalogData(countries: countryList, channelsByCountry: byCountry);
  }
}
