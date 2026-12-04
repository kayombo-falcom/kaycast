import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../data/live_api.dart';
import '../domain/live_station.dart';

final liveApiProvider =
    Provider<LiveApi>((ref) => LiveApi(ref.watch(dioProvider)));

/// The YouTube Live list. Reloaded every few minutes while the app runs,
/// keeping the last list on screen meanwhile.
final liveListProvider = FutureProvider<LiveList>((ref) {
  final timer = Timer(const Duration(minutes: 5), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(liveApiProvider).list();
});

/// The station behind a YouTube channel's id, while it is listed.
final liveStationProvider =
    Provider.family<LiveStation?, String>((ref, channelId) {
  final stations = ref.watch(liveListProvider).value?.stations ?? const [];
  return stations
      .where((s) => '${LiveStation.idPrefix}${s.id}' == channelId)
      .firstOrNull;
});

/// Stations that can play now, in list order: for Up/Down and "Watch
/// another live".
final playableLiveChannelsProvider = Provider<List<Channel>>((ref) => [
      for (final s in ref.watch(liveListProvider).value?.stations ?? const [])
        if (s.issue == null) s.toChannel(),
    ]);

/// One line under a station's name: what's on, when it starts, or when it
/// is usually live.
String liveCaption(LiveStation station) {
  String time(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';
  final startsAt = station.startsAt?.toLocal();
  final usual = station.usualTime;
  return switch (station.status) {
    // Stations often start titles with a red dot or "LIVE:".
    LiveStatus.live => station.title
            ?.replaceFirst(RegExp(r'^\W*(live\W*)?', caseSensitive: false), '')
            .trim() ??
        'Live now',
    LiveStatus.upcoming when startsAt != null => 'Starts at ${time(startsAt)}',
    _ when usual != null => 'Usually live around ${time(usual)}',
    _ => 'Not live right now',
  };
}

String _two(int n) => n.toString().padLeft(2, '0');

/// The country chip on YouTube Live: a country code, [world] for
/// international stations, or null for all.
class LiveCountry extends Notifier<String?> {
  static const String world = 'world';

  @override
  String? build() => null;

  void select(String? code) => state = code;
}

final liveCountryProvider =
    NotifierProvider<LiveCountry, String?>(LiveCountry.new);
