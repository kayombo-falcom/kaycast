import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../player/presentation/player_providers.dart';
import 'update_controller.dart';

/// Shown across the top when a newer KayCast is out, never while a channel
/// plays. Closed, it stays in Settings.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(updateProvider);
    final playing =
        ref.watch(playbackProvider.select((p) => p.channel != null));
    final typography = FluentTheme.of(context).typography;
    final highlight = AppPalette.of(context).highlight;
    final show = update != null && !update.closed && !playing;
    return AnimatedSize(
      duration: kAppTransition,
      curve: Curves.easeOutCubic,
      child: !show
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              container: true,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                decoration: BoxDecoration(
                  color: highlight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(color: highlight.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(update.status, style: typography.body)),
                    const SizedBox(width: 12),
                    const UpdateButton(),
                    IconButton(
                      icon: const Icon(WindowsIcons.chrome_close,
                          size: 12, semanticLabel: 'Close'),
                      onPressed: ref.read(updateProvider.notifier).closeBanner,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Starts the update, or installs one that waited. Nothing when KayCast is
/// up to date.
class UpdateButton extends ConsumerWidget {
  const UpdateButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(updateProvider.select((u) => u?.step));
    if (step == null) return const SizedBox.shrink();
    return FilledButton(
      onPressed: step == UpdateStep.downloading
          ? null
          : ref.read(updateProvider.notifier).install,
      child: Text(step == UpdateStep.ready ? 'Install' : 'Update'),
    );
  }
}
