/// Core data types for the channel catalog. No Flutter or network code here.
library;

class Country {
  const Country({required this.code, required this.name, required this.flag});

  /// ISO 3166-1 alpha-2 code, for example `TZ`.
  final String code;
  final String name;

  /// Flag emoji.
  final String flag;
}

class StreamSource {
  const StreamSource({
    required this.url,
    this.referrer,
    this.userAgent,
    this.quality,
  });

  final String url;
  final String? referrer;
  final String? userAgent;

  /// For example `720p`; may be missing.
  final String? quality;

  /// HTTP headers some servers require before they send the stream.
  Map<String, String> get httpHeaders => {
        if (referrer != null && referrer!.isNotEmpty) 'Referer': referrer!,
        if (userAgent != null && userAgent!.isNotEmpty)
          'User-Agent': userAgent!,
      };

  /// Higher is better; 0 when unknown.
  int get qualityRank {
    final match = RegExp(r'(\d+)').firstMatch(quality ?? '');
    return match == null ? 0 : int.parse(match.group(1)!);
  }
}

class Channel {
  const Channel({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.categories,
    required this.streams,
    this.logoUrl,
    this.youtubeUrl,
  });

  final String id;
  final String name;
  final String countryCode;
  final List<String> categories;

  /// Ordered best quality first.
  final List<StreamSource> streams;
  final String? logoUrl;

  /// Set for a YouTube Live station: its live video or channel on YouTube.
  /// Its stream is then a player page, shown in a web view.
  final String? youtubeUrl;

  bool get isYouTube => youtubeUrl != null;
}
