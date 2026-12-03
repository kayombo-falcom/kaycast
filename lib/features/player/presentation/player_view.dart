import 'dart:async';

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../core/constants/api_constants.dart';
import '../../catalog/domain/entities.dart';
import '../../catalog/presentation/catalog_providers.dart';

/// Plays the selected channel. If a stream fails or does not start within
/// [ApiConstants.streamStartTimeout], the channel's next stream is tried.
class PlayerView extends ConsumerStatefulWidget {
  const PlayerView({super.key});

  @override
  ConsumerState<PlayerView> createState() => _PlayerViewState();
}

class _PlayerViewState extends ConsumerState<PlayerView> {
  late final Player _player = Player();
  late final VideoController _video = VideoController(_player);

  final List<StreamSubscription<Object?>> _subs = [];
  Timer? _startTimer;
  Channel? _channel;
  int _index = 0;
  int _failedIndex = -1;
  String? _status;
  double _volume = 100;

  @override
  void initState() {
    super.initState();
    _subs.add(_player.stream.error.listen((_) => _onStreamFailed()));
    _subs.add(_player.stream.width.listen((w) {
      if (w != null && w > 0) _startTimer?.cancel();
    }));
  }

  Future<void> _play(Channel channel, int index) async {
    _startTimer?.cancel();
    if (index >= channel.streams.length) {
      await _player.stop();
      setState(() => _status = '${channel.name} is offline right now.');
      return;
    }
    setState(() {
      _channel = channel;
      _index = index;
      _status = index == 0 ? null : 'Trying another stream...';
    });
    final source = channel.streams[index];
    await _player.open(Media(source.url, httpHeaders: source.httpHeaders));
    _startTimer = Timer(ApiConstants.streamStartTimeout, _onStreamFailed);
  }

  void _onStreamFailed() {
    final channel = _channel;
    if (channel == null || _failedIndex == _index) return;
    _failedIndex = _index;
    _play(channel, _index + 1);
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Channel?>(selectedChannelProvider, (previous, next) {
      if (next != null && next.id != previous?.id) {
        _failedIndex = -1;
        _play(next, 0);
      }
    });

    final typography = FluentTheme.of(context).typography;
    final channel = _channel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            color: const Color(0xFF000000),
            child: channel == null
                ? const Center(child: Text('Pick a channel to start watching'))
                : Video(controller: _video, controls: NoVideoControls),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              StreamBuilder<bool>(
                stream: _player.stream.playing,
                initialData: false,
                builder: (context, snap) => Button(
                  onPressed: channel == null ? null : _player.playOrPause,
                  child: Text(snap.data == true ? 'Pause' : 'Play'),
                ),
              ),
              const SizedBox(width: 16),
              const Text('Volume'),
              SizedBox(
                width: 160,
                child: Slider(
                  value: _volume,
                  max: 100,
                  onChanged: (v) {
                    setState(() => _volume = v);
                    _player.setVolume(v);
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(channel?.name ?? '', style: typography.bodyStrong),
                    if (_status != null) Text(_status!),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
