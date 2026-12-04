import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../core/network/connection.dart';
import '../../../../shared/widgets/channel_logo.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../playback_controller.dart';
import '../player_providers.dart';

/// Drawn over the video while it is not simply playing: connecting,
/// trying a backup stream, buffering, or offline. Always in the dark theme,
/// because it sits on video.
class PlaybackOverlay extends ConsumerWidget {
  const PlaybackOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playbackProvider);
    final channel = playback.channel;
    if (channel == null) return const SizedBox.shrink();

    if (playback.phase == PlaybackPhase.buffering) {
      // The last frame stays visible; clicks still reach the video.
      return const IgnorePointer(child: Center(child: ProgressRing()));
    }

    final Widget? content = switch (playback.phase) {
      PlaybackPhase.connecting || PlaybackPhase.tryingBackup => _Loading(
          channelName: channel.name,
          logoUrl: channel.logoUrl,
          title: playback.phase == PlaybackPhase.connecting
              ? 'Connecting to ${channel.name}'
              : 'Trying a backup stream',
          detail:
              'Stream ${playback.streamIndex + 1} of ${playback.streamCount}',
        ),
      PlaybackPhase.offline => _Offline(playback: playback),
      PlaybackPhase.noInternet => const _NoInternet(),
      _ => null,
    };

    return AnimatedSwitcher(
      duration: kAppTransition,
      child: content == null
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(playback.phase),
              color: AppPalette.of(context).background.withValues(alpha: 0.92),
              alignment: Alignment.center,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: content,
              ),
            ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({
    required this.channelName,
    required this.logoUrl,
    required this.title,
    required this.detail,
  });

  final String channelName;
  final String? logoUrl;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 84,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const SizedBox.square(
                dimension: 84,
                child: ProgressRing(strokeWidth: 3),
              ),
              ChannelLogo(name: channelName, url: logoUrl),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(title, style: typography.bodyStrong, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(detail,
            style: typography.caption
                ?.copyWith(color: AppPalette.of(context).muted)),
      ],
    );
  }
}

class _Offline extends ConsumerWidget {
  const _Offline({required this.playback});

  final PlaybackState playback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typography = FluentTheme.of(context).typography;
    final controller = ref.read(playbackProvider.notifier);
    final next = playback.nextChannel;
    final channel = playback.channel!;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _WarningBadge(WindowsIcons.warning),
          const SizedBox(height: 16),
          Text("${channel.name} isn't responding",
              style: typography.subtitle, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            channel.streams.length == 1
                ? 'Its stream did not respond.'
                : 'None of its ${channel.streams.length} streams responded.',
            style:
                typography.body?.copyWith(color: AppPalette.of(context).muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (next != null)
                FilledButton(
                  onPressed: () =>
                      ref.read(selectedChannelProvider.notifier).select(next),
                  child: Text('Watch ${next.name} instead'),
                ),
              Button(
                  onPressed: controller.retry, child: const Text('Try again')),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Switching to ${next.name} in '
                  '${PlaybackController.autoNextDelay.inSeconds} s',
                  style: typography.caption
                      ?.copyWith(color: AppPalette.of(context).muted),
                ),
                HyperlinkButton(
                  onPressed: controller.stayOnChannel,
                  child: const Text('Stay here'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The internet is down: nothing is wrong with the channel, and it resumes
/// by itself when the connection is back.
class _NoInternet extends ConsumerWidget {
  const _NoInternet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typography = FluentTheme.of(context).typography;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _WarningBadge(WindowsIcons.network_offline),
          const SizedBox(height: 16),
          Text("You're offline",
              style: typography.subtitle, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            'The channel will continue when your internet connection is back.',
            style:
                typography.body?.copyWith(color: AppPalette.of(context).muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Button(
            onPressed: ref.read(connectionProvider.notifier).check,
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

/// Warning icon in a soft amber circle.
class _WarningBadge extends StatelessWidget {
  const _WarningBadge(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Icon(icon, size: 26, color: AppColors.warning),
    );
  }
}
