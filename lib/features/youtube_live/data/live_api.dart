import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/failure.dart';
import '../domain/live_station.dart';

/// Downloads the station list from live.json, then reads each station's
/// /live page, the same page a viewer would open, to see what it is
/// streaming. YouTube blocks these pages for servers, so this runs here.
class LiveApi {
  LiveApi(this._dio);

  final Dio _dio;

  static final Options _youtubePage = Options(
    responseType: ResponseType.plain,
    headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
          'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36',
      'Accept-Language': 'en-US',
      'Cookie': 'CONSENT=YES+1',
    },
  );

  static final _video = RegExp(
      r'<link rel="canonical" href="https://www\.youtube\.com/watch\?v=([\w-]{11})"');
  static final _channelPage = RegExp(
      r'<link rel="canonical" href="https://www\.youtube\.com/channel/UC[\w-]{22}"');
  static final _title = RegExp(
      r'"videoDetails":\{"videoId":"[\w-]{11}","title":"((?:[^"\\]|\\.)*)"');
  static final _owner =
      RegExp(r'"videoDetails":\{.*?"channelId":"(UC[\w-]{22})"');
  static final _upcoming = RegExp(r'"upcomingEventData":\{"startTime":"(\d+)"');

  Future<LiveList> list() async {
    final List<LiveStation> stations;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
          '${ApiConstants.liveBaseUrl}${ApiConstants.liveList}');
      stations = [
        for (final s in response.data!['stations'] as List)
          LiveStation.fromJson(s as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw Failure('Could not load the YouTube Live list. (${e.type.name})');
    }

    final checked = await Future.wait(stations.map(_check));
    // Most pages unreadable means YouTube or the connection failed, not
    // that everyone went off air.
    if (checked.where((s) => s == null).length > stations.length ~/ 2) {
      throw const Failure('Could not reach YouTube.');
    }
    return LiveList(
      updated: DateTime.now(),
      stations: [
        for (var i = 0; i < stations.length; i++) checked[i] ?? stations[i],
      ],
    );
  }

  /// The station with what it is streaming, or null when its page can't be
  /// read.
  Future<LiveStation?> _check(LiveStation station) async {
    final String page;
    try {
      final response = await _dio.get<String>(
        'https://www.youtube.com/channel/${station.channelId}/live',
        options: _youtubePage,
      );
      page = response.data!;
    } on DioException {
      return null;
    }

    // Without a live or scheduled video, /live shows the channel page.
    final video = _video.firstMatch(page);
    if (video == null) return _channelPage.hasMatch(page) ? station : null;
    if (_owner.firstMatch(page)?.group(1) != station.channelId) return station;

    final upcoming = _upcoming.firstMatch(page);
    final status = upcoming != null && page.contains('"isUpcoming":true')
        ? LiveStatus.upcoming
        : page.contains('"isLive":true')
            ? LiveStatus.live
            : LiveStatus.offline;
    if (status == LiveStatus.offline) return station;

    final title = _title.firstMatch(page)?.group(1);
    return LiveStation(
      id: station.id,
      name: station.name,
      channelId: station.channelId,
      countryCode: station.countryCode,
      logoUrl: station.logoUrl,
      status: status,
      videoId: video.group(1),
      title: title == null ? null : jsonDecode('"$title"') as String,
      startsAt: upcoming == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              int.parse(upcoming.group(1)!) * 1000,
              isUtc: true),
      embeddable: page.contains('"playableInEmbed":true'),
    );
  }
}
