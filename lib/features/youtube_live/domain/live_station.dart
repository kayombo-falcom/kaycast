/// A TV station's YouTube channel, as listed in live/stations.json, and what it is
/// streaming. No Flutter or network code here.
library;

import '../../../core/constants/api_constants.dart';
import '../../catalog/domain/entities.dart';

enum LiveStatus { live, upcoming, offline }

/// Why a YouTube station can't play in KayCast right now.
enum LiveIssue {
  /// Not streaming at the moment.
  notLive,

  /// The live stream stopped while watching.
  ended,

  /// The station doesn't allow playing in other apps, or in this country.
  blocked,

  /// Microsoft Edge WebView2 is missing.
  noWebView,

  /// The player did not start.
  failed,
}

class LiveStation {
  const LiveStation({
    required this.id,
    required this.name,
    required this.channelId,
    required this.status,
    this.countryCode,
    this.logoUrl,
    this.videoId,
    this.title,
    this.startsAt,
    this.embeddable = false,
  });

  factory LiveStation.fromJson(Map<String, dynamic> json) => LiveStation(
        id: json['id'] as String,
        name: json['name'] as String,
        channelId: json['channelId'] as String,
        status: LiveStatus.offline,
        countryCode: json['country'] as String?,
        logoUrl: json['logo'] as String?,
      );

  /// Channel ids of YouTube stations start with this, so they never clash
  /// with catalogue channels.
  static const String idPrefix = 'youtube:';

  final String id;
  final String name;
  final String channelId;
  final LiveStatus status;

  /// Null for international stations, shown under World.
  final String? countryCode;
  final String? logoUrl;
  final String? videoId;

  /// The live or upcoming video's title, as the station wrote it.
  final String? title;
  final DateTime? startsAt;
  final bool embeddable;

  bool get isLive => status == LiveStatus.live;

  /// A frame from the live or upcoming video, which YouTube keeps fresh.
  String? get previewUrl => videoId == null || status == LiveStatus.offline
      ? null
      : 'https://i.ytimg.com/vi/$videoId/'
          '${isLive ? 'hqdefault_live' : 'hqdefault'}.jpg';

  /// Why it can't play now, or null when it can.
  LiveIssue? get issue => !isLive
      ? LiveIssue.notLive
      : embeddable
          ? null
          : LiveIssue.blocked;

  /// For the player and lists; it has a stream only when it can play here.
  Channel toChannel() => Channel(
        id: '$idPrefix$id',
        name: name,
        countryCode: countryCode ?? '',
        categories: const [],
        streams: [
          if (issue == null)
            StreamSource(
              url: '${ApiConstants.liveBaseUrl}${ApiConstants.livePlayer}'
                  '?v=$videoId',
            ),
        ],
        logoUrl: logoUrl,
        youtubeUrl: videoId != null && status != LiveStatus.offline
            ? 'https://www.youtube.com/watch?v=$videoId'
            : 'https://www.youtube.com/channel/$channelId',
      );
}

/// The stations and when they were checked.
class LiveList {
  const LiveList({required this.updated, required this.stations});

  final DateTime updated;
  final List<LiveStation> stations;
}
