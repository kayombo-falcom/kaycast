import 'dart:async';

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../app/theme.dart';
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
    final palette = AppPalette.of(context);
    final channel = _channel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: AnimatedContainer(
              duration: kAppTransition,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: channel == null
                    ? palette.surface
                    : const Color(0xFF000000),
                borderRadius: BorderRadius.circular(AppRadius.panel),
                border: Border.all(color: palette.border),
              ),
              child: AnimatedSwitcher(
                duration: kAppTransition,
                child: channel == null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: palette.background,
                                shape: BoxShape.circle,
                                border: Border.all(color: palette.border),
                              ),
                              child: Icon(FluentIcons.t_v_monitor,
                                  size: 28, color: palette.muted),
                            ),
                            const SizedBox(height: 16),
                            Text('Nothing playing yet',
                                style: typography.subtitle),
                            const SizedBox(height: 6),
                            Text(
                              'Choose a country, then pick a channel to start watching.',
                              textAlign: TextAlign.center,
                              style: typography.body
                                  ?.copyWith(color: palette.muted),
                            ),
                          ],
                        ),
                      )
                    : Video(controller: _video, controls: NoVideoControls),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              StreamBuilder<bool>(
                stream: _player.stream.playing,
                initialData: false,
                builder: (context, snap) => IconButton(
                  icon: Icon(
                    snap.data == true ? FluentIcons.pause : FluentIcons.play,
                    size: 18,
                  ),
                  onPressed: channel == null ? null : _player.playOrPause,
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                _volume == 0 ? FluentIcons.volume0 : FluentIcons.volume3,
                size: 16,
                color: palette.muted,
              ),
              SizedBox(
                width: 140,
                child: Slider(
                  value: _volume,
                  max: 100,
                  onChanged: (v) {
                    setState(() => _volume = v);
                    _player.setVolume(v);
                  },
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(channel?.name ?? '', style: typography.bodyStrong),
                    if (_status != null)
                      Text(_status!,
                          style: typography.caption
                              ?.copyWith(color: palette.muted)),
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
