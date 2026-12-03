import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import '../../../core/constants/api_constants.dart';
import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';
import 'player_providers.dart';

class PlaybackState {
  const PlaybackState({this.channel, this.status});

  /// The channel being played, or null before one is picked.
  final Channel? channel;

  /// Shown under the channel name, for example while trying another stream.
  final String? status;
}

/// Plays the selected channel. If a stream fails or does not start within
/// [ApiConstants.streamStartTimeout], the channel's next stream is tried.
class PlaybackController extends Notifier<PlaybackState> {
  Timer? _startTimer;
  int _index = 0;
  int _failedIndex = -1;
  double _volumeBeforeMute = 100;

  Player get _player => ref.read(playerProvider);

  @override
  PlaybackState build() {
    final subs = [
      _player.stream.error.listen((_) => _onStreamFailed()),
      _player.stream.width.listen((w) {
        if (w != null && w > 0) _startTimer?.cancel();
      }),
    ];
    ref.onDispose(() {
      _startTimer?.cancel();
      for (final s in subs) {
        s.cancel();
      }
    });
    ref.listen<Channel?>(selectedChannelProvider, (previous, next) {
      if (next != null && next.id != previous?.id) {
        _failedIndex = -1;
        _play(next, 0);
      }
    });
    return const PlaybackState();
  }

  Future<void> _play(Channel channel, int index) async {
    _startTimer?.cancel();
    if (index >= channel.streams.length) {
      await _player.stop();
      state = PlaybackState(
        channel: channel,
        status: '${channel.name} is offline right now.',
      );
      return;
    }
    _index = index;
    state = PlaybackState(
      channel: channel,
      status: index == 0 ? null : 'Trying another stream...',
    );
    final source = channel.streams[index];
    await _player.open(Media(source.url, httpHeaders: source.httpHeaders));
    _startTimer = Timer(ApiConstants.streamStartTimeout, _onStreamFailed);
  }

  void _onStreamFailed() {
    final channel = state.channel;
    if (channel == null || _failedIndex == _index) return;
    _failedIndex = _index;
    _play(channel, _index + 1);
  }

  void playOrPause() => _player.playOrPause();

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
