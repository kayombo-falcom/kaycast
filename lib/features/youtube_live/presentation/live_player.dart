import 'dart:async';
import 'dart:convert';

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_windows/webview_windows.dart';

/// What the YouTube player page reports to the playback controller.
enum LivePlayerEvent { playing, buffering, ended, blocked, failed }

class LivePlayerState {
  const LivePlayerState({this.controller, this.playing = false});

  /// Set once the web view is ready, for [LivePlayerSurface].
  final WebviewController? controller;

  /// Playing or about to: false when paused, ended or stopped.
  final bool playing;
}

/// YouTube's player page (live/player.html) in an Edge WebView2, driven by
/// the app's own controls. One web view, reused for every station.
class LivePlayer extends Notifier<LivePlayerState> {
  final _events = StreamController<LivePlayerEvent>.broadcast();
  StreamSubscription<dynamic>? _messages;
  double _volume = 100;

  Stream<LivePlayerEvent> get events => _events.stream;

  @override
  LivePlayerState build() {
    ref.onDispose(() {
      _messages?.cancel();
      _events.close();
      state.controller?.dispose();
    });
    return const LivePlayerState();
  }

  /// Opens the player page [url] at [volume]. False when WebView2 is not
  /// installed.
  Future<bool> open(String url, double volume) async {
    var controller = state.controller;
    if (controller == null) {
      if (await WebviewController.getWebViewVersion() == null) return false;
      controller = WebviewController();
      await controller.initialize();
      await controller.setBackgroundColor(const Color(0xFF000000));
      await controller.setPopupWindowPolicy(WebviewPopupWindowPolicy.deny);
      _messages = controller.webMessage.listen(_onMessage);
      state = LivePlayerState(controller: controller);
    }
    _volume = volume;
    await controller.loadUrl(url);
    return true;
  }

  void _onMessage(dynamic raw) {
    final message = raw is String ? jsonDecode(raw) : raw;
    if (message is! Map) return;
    switch (message['type']) {
      case 'ready':
        setVolume(_volume);
      case 'state':
        final playerState = message['state'];
        state = LivePlayerState(
          controller: state.controller,
          playing: playerState == 'playing' || playerState == 'buffering',
        );
        final event = switch (playerState) {
          'playing' => LivePlayerEvent.playing,
          'buffering' => LivePlayerEvent.buffering,
          'ended' => LivePlayerEvent.ended,
          _ => null,
        };
        if (event != null) _events.add(event);
      case 'error':
        // 101 and 150: the owner blocks other apps or this country.
        _events.add(const {101, 150}.contains(message['code'])
            ? LivePlayerEvent.blocked
            : LivePlayerEvent.failed);
    }
  }

  void playOrPause() => _call(state.playing ? 'pause()' : 'play()');

  void setVolume(double volume) {
    _volume = volume;
    _call('setVolume(${volume.round()})');
  }

  /// Stops the video and its sound.
  void stop() {
    final controller = state.controller;
    if (controller == null) return;
    controller.loadUrl('about:blank');
    state = LivePlayerState(controller: controller);
  }

  void _call(String command) =>
      state.controller?.executeScript('window.kaycast?.$command');
}

final livePlayerProvider =
    NotifierProvider<LivePlayer, LivePlayerState>(LivePlayer.new);

/// The YouTube picture. Clicks go to KayCast, not YouTube, so the video
/// reacts like any other channel.
class LivePlayerSurface extends ConsumerWidget {
  const LivePlayerSurface({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller =
        ref.watch(livePlayerProvider.select((s) => s.controller));
    if (controller == null) return const SizedBox.shrink();
    return IgnorePointer(child: Webview(controller));
  }
}
