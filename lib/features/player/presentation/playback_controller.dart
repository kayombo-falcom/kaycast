import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/connection.dart';
import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../library/presentation/library_providers.dart';
import '../../usage/presentation/usage_providers.dart';
import '../../youtube_live/domain/live_station.dart';
import '../../youtube_live/presentation/live_providers.dart';
import '../../youtube_live/presentation/live_player.dart';
import 'player_providers.dart';

/// What the player is doing, so each step can be drawn clearly.
enum PlaybackPhase {
  /// Nothing picked yet.
  idle,

  /// Opening the channel's first stream.
  connecting,

  /// The first stream failed; trying the next one.
  tryingBackup,

  /// Video is showing.
  playing,

  /// Video started but is waiting for data.
  buffering,

  /// Every stream failed.
  offline,

  /// The internet is down, so the channel itself is not to blame.
  noInternet,

  /// A YouTube station that can't play here; [PlaybackState.issue] says
  /// why.
  unavailable,
}

class PlaybackState {
  const PlaybackState({
    this.channel,
    this.phase = PlaybackPhase.idle,
    this.streamIndex = 0,
    this.nextChannel,
    this.issue,
  });

  /// The channel being played, or null before one is picked.
  final Channel? channel;

  final PlaybackPhase phase;

  /// Which of the channel's streams is being tried, from 0.
  final int streamIndex;

  /// When [phase] is offline: the channel that starts next, unless the user
  /// stays.
  final Channel? nextChannel;

  /// When [phase] is unavailable: why.
  final LiveIssue? issue;

  int get streamCount => channel?.streams.length ?? 0;

  /// Shown under the channel name in the control bar.
  String? get status => switch (phase) {
        PlaybackPhase.connecting => 'Connecting...',
        PlaybackPhase.tryingBackup =>
          'Trying stream ${streamIndex + 1} of $streamCount...',
        PlaybackPhase.buffering => 'Buffering...',
        PlaybackPhase.offline => '${channel?.name} is offline right now.',
        PlaybackPhase.noInternet => 'No internet connection.',
        PlaybackPhase.unavailable => switch (issue) {
            LiveIssue.notLive => 'Not live right now.',
            LiveIssue.ended => 'The live stream has ended.',
            LiveIssue.blocked => 'Only on YouTube.',
            LiveIssue.noWebView => 'Needs Microsoft Edge WebView2.',
            _ => "Couldn't start.",
          },
        PlaybackPhase.playing when channel?.isYouTube ?? false =>
          'Streaming from YouTube',
        _ => null,
      };
}

/// Plays the selected channel. If a stream fails or does not start within
/// [ApiConstants.streamStartTimeout], the channel's next stream is tried.
/// When all fail, the channel is marked offline and the next working
/// channel of the same country starts after [autoNextDelay].
class PlaybackController extends Notifier<PlaybackState> {
  static const Duration autoNextDelay = Duration(seconds: 5);

  Timer? _startTimer;
  Timer? _nextTimer;
  int _failedIndex = -1;
  double _volumeBeforeMute = 100;

  /// The channel already counted as watched, so buffering or a retry does
  /// not count it again.
  String? _countedId;

  Player get _player => ref.read(playerProvider);
  LivePlayer get _live => ref.read(livePlayerProvider.notifier);
  bool get _onYouTube => state.channel?.isYouTube ?? false;

  @override
  PlaybackState build() {
    final subs = [
      _player.stream.error.listen((_) => _onStreamFailed()),
      _player.stream.width.listen((w) {
        if (w != null && w > 0) _onVideoShown();
      }),
      _player.stream.buffering.listen(_onBuffering),
      // The main player keeps the volume, so both players share it.
      _player.stream.volume.listen((v) {
        if (_onYouTube) _live.setVolume(v);
      }),
      _live.events.listen(_onLiveEvent),
    ];
    ref.onDispose(() {
      _startTimer?.cancel();
      _nextTimer?.cancel();
      for (final s in subs) {
        s.cancel();
      }
    });
    // Resume by itself when the connection comes back.
    ref.listen<bool>(connectionProvider, (_, online) {
      if (online && state.phase == PlaybackPhase.noInternet) retry();
    });
    ref.listen<Channel?>(selectedChannelProvider, (previous, next) {
      if (next == null) {
        _stop();
      } else if (next.id != previous?.id) {
        _failedIndex = -1;
        _countedId = null;
        _play(next, 0);
      }
    });
    return const PlaybackState();
  }

  Future<void> _play(Channel channel, int index) async {
    _startTimer?.cancel();
    _nextTimer?.cancel();
    if (channel.isYouTube) return _playYouTube(channel);
    _live.stop();
    if (index >= channel.streams.length) {
      await _player.stop();
      ref.read(offlineChannelsProvider.notifier).set(channel.id, true);
      _report('stream_failed', {'channel_id': channel.id, 'reason': 'offline'});
      final next = await _neighbour(channel, 1, skipOffline: true);
      state = PlaybackState(
        channel: channel,
        phase: PlaybackPhase.offline,
        streamIndex: index,
        nextChannel: next,
      );
      if (next != null) {
        _nextTimer = Timer(autoNextDelay,
            () => ref.read(selectedChannelProvider.notifier).select(next));
      }
      return;
    }
    state = PlaybackState(
      channel: channel,
      phase: index == 0 ? PlaybackPhase.connecting : PlaybackPhase.tryingBackup,
      streamIndex: index,
    );
    final source = channel.streams[index];
    await _player.open(Media(source.url, httpHeaders: source.httpHeaders));
    _startTimer = Timer(ApiConstants.streamStartTimeout, _onStreamFailed);
  }

  /// YouTube stations have one stream, their player page, shown in the web
  /// player. Without it, the station can't play here and says why.
  Future<void> _playYouTube(Channel channel) async {
    await _player.stop();
    if (channel.streams.isEmpty) {
      _live.stop();
      final issue = ref.read(liveStationProvider(channel.id))?.issue;
      return _unavailable(issue ?? LiveIssue.notLive, channel);
    }
    state = PlaybackState(channel: channel, phase: PlaybackPhase.connecting);
    if (!await _live.open(channel.streams.first.url, _player.state.volume)) {
      return _unavailable(LiveIssue.noWebView, channel);
    }
    _startTimer = Timer(ApiConstants.liveStartTimeout,
        () => _onLiveEvent(LivePlayerEvent.failed));
  }

  void _onLiveEvent(LivePlayerEvent event) {
    if (!_onYouTube || state.phase == PlaybackPhase.unavailable) return;
    switch (event) {
      case LivePlayerEvent.playing:
        _onVideoShown();
      case LivePlayerEvent.buffering:
        _onBuffering(true);
      case LivePlayerEvent.ended:
        _unavailable(LiveIssue.ended);
      case LivePlayerEvent.blocked:
        _unavailable(LiveIssue.blocked);
      case LivePlayerEvent.failed:
        _onYouTubeFailed();
    }
  }

  Future<void> _onYouTubeFailed() async {
    final channel = state.channel;
    if (!await ref.read(connectionProvider.notifier).check()) {
      _live.stop();
      state = PlaybackState(channel: channel, phase: PlaybackPhase.noInternet);
      return;
    }
    if (state.channel?.id == channel?.id) _unavailable(LiveIssue.failed);
  }

  /// Shows why [channel], by default the current one, can't play.
  void _unavailable(LiveIssue issue, [Channel? channel]) {
    _startTimer?.cancel();
    _live.stop();
    final failed = channel ?? state.channel;
    if (issue == LiveIssue.noWebView) {
      _report('player_error', {'reason': 'webview_missing'});
    } else if (failed != null) {
      _report('stream_failed', {
        'channel_id': failed.id,
        'reason': switch (issue) {
          LiveIssue.notLive || LiveIssue.ended => 'offline',
          LiveIssue.blocked => 'embed_blocked',
          _ => 'timeout',
        },
      });
    }
    state = PlaybackState(
      channel: channel ?? state.channel,
      phase: PlaybackPhase.unavailable,
      issue: issue,
    );
  }

  Future<void> _onStreamFailed() async {
    final channel = state.channel;
    final index = state.streamIndex;
    if (channel == null || _failedIndex == index) return;
    if (state.phase == PlaybackPhase.offline ||
        state.phase == PlaybackPhase.noInternet) {
      return;
    }
    _failedIndex = index;
    _startTimer?.cancel();
    if (!await ref.read(connectionProvider.notifier).check()) {
      await _player.stop();
      state = PlaybackState(
          channel: channel,
          phase: PlaybackPhase.noInternet,
          streamIndex: index);
      return;
    }
    // Still the same attempt: the user may have switched channel meanwhile.
    if (state.channel?.id == channel.id && state.streamIndex == index) {
      _play(channel, index + 1);
    }
  }

  void _onVideoShown() {
    _startTimer?.cancel();
    final channel = state.channel;
    if (channel == null || state.phase == PlaybackPhase.playing) return;
    state = PlaybackState(
      channel: channel,
      phase: PlaybackPhase.playing,
      streamIndex: state.streamIndex,
    );
    if (_countedId != channel.id) {
      _countedId = channel.id;
      _report('channel_played', channelProps(ref, channel));
      // A backup stream saved it.
      if (state.streamIndex > 0) {
        _report('fallback_used', {'channel_id': channel.id});
      }
    }
    // YouTube stations come and go with the station list, so they stay out of
    // the catalogue's history and offline list.
    if (channel.isYouTube) return;
    ref.read(offlineChannelsProvider.notifier).set(channel.id, false);
    ref.read(historyProvider.notifier).add(channel.id);
  }

  void _onBuffering(bool buffering) {
    final phase = state.phase;
    if (phase != PlaybackPhase.playing && phase != PlaybackPhase.buffering) {
      return;
    }
    final next = buffering ? PlaybackPhase.buffering : PlaybackPhase.playing;
    if (next == phase) return;
    state = PlaybackState(
      channel: state.channel,
      phase: next,
      streamIndex: state.streamIndex,
    );
  }

  /// The channel [step] places away in the same country's list, wrapping
  /// around; for a YouTube station, among the stations live now. With
  /// [skipOffline], channels known to be offline are skipped.
  Future<Channel?> _neighbour(Channel from, int step,
      {bool skipOffline = false}) async {
    final live = ref.read(playableLiveChannelsProvider);
    final list = !from.isYouTube
        ? await ref
            .read(catalogRepositoryProvider)
            .getChannels(from.countryCode)
        : live.any((c) => c.id == from.id)
            ? live
            : [from, ...live];
    if (list.length < 2) return null;
    final offline = skipOffline
        ? (ref.read(offlineChannelsProvider).value ?? const {})
        : const <String, DateTime>{};
    final start = list.indexWhere((c) => c.id == from.id);
    for (var i = 1; i < list.length; i++) {
      final c = list[(start + step * i) % list.length];
      if (c.id != from.id && !offline.containsKey(c.id)) return c;
    }
    return null;
  }

  /// Goes to the next ([step] 1) or previous ([step] -1) channel.
  Future<void> switchChannel(int step) async {
    final channel = state.channel;
    if (channel == null) return;
    final next = await _neighbour(channel, step);
    if (next != null) ref.read(selectedChannelProvider.notifier).select(next);
  }

  /// Cancels the automatic move to the next channel after a failure.
  void stayOnChannel() {
    _nextTimer?.cancel();
    state = PlaybackState(
      channel: state.channel,
      phase: state.phase,
      streamIndex: state.streamIndex,
    );
  }

  /// Tries the current channel again from its first stream.
  void retry() {
    final channel = state.channel;
    if (channel == null) return;
    _failedIndex = -1;
    _play(channel, 0);
  }

  void _stop() {
    _startTimer?.cancel();
    _nextTimer?.cancel();
    _player.stop();
    _live.stop();
    state = const PlaybackState();
  }

  /// Counts [event] (anonymous usage).
  void _report(String event, Map<String, Object?> props) =>
      ref.read(usageProvider).track(event, props);

  void playOrPause() =>
      _onYouTube ? _live.playOrPause() : _player.playOrPause();

  void setVolume(double volume) => _player.setVolume(volume.clamp(0, 100));

  void changeVolume(double delta) => setVolume(_player.state.volume + delta);

  void toggleMute() {
    final volume = _player.state.volume;
    if (volume > 0) {
      _volumeBeforeMute = volume;
      setVolume(0);
    } else {
      setVolume(_volumeBeforeMute);
    }
  }
}
