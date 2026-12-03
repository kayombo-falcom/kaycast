import 'dart:io';

import 'package:fluent_ui/fluent_ui.dart';

import '../../../app/theme.dart';
import '../../../core/constants/app_info.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../feedback/presentation/feedback_dialog.dart';

/// Opens About: version, who made the app, links and credits.
Future<void> showAboutKayCast(BuildContext context) => showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const _AboutDialog(),
    );

/// Opens [url] in the default browser.
void _open(String url) => Process.start('explorer', [url]);

class _AboutDialog extends StatelessWidget {
  const _AboutDialog();

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final muted = typography.body?.copyWith(color: palette.muted);

    Widget link(String label, String url) => HyperlinkButton(
          onPressed: () => _open(url),
          child: Text(label),
        );

    return ContentDialog(
      constraints: const BoxConstraints(maxWidth: 460),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppLogo(size: 48),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppInfo.name, style: typography.subtitle),
                    Text('Version ${AppInfo.version}', style: muted),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Live TV from around the world, for Windows.',
                style: typography.body),
            const SizedBox(height: 20),
            Row(
              children: [
                Text('Made by', style: typography.bodyStrong),
                Tooltip(
                  message: AppInfo.profileUrl,
                  child: link(AppInfo.developer, AppInfo.profileUrl),
                ),
              ],
            ),
            Wrap(
              children: [
                link('Portfolio', AppInfo.portfolioUrl),
                HyperlinkButton(
                  onPressed: () {
                    // About closes first, so open from the app's navigator.
                    final navigator = Navigator.of(context)..pop();
                    showFeedbackDialog(navigator.context);
                  },
                  child: const Text('Send feedback'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Credits', style: typography.bodyStrong),
            const SizedBox(height: 4),
            Text(
              'Each stream belongs to its broadcaster. KayCast hosts no '
              'video.',
              style: muted,
            ),
            Text('Video playback by media_kit and mpv.', style: muted),
            const SizedBox(height: 16),
            Text(
              'No account needed. Favorites and history stay on this PC.',
              style: muted,
            ),
            const SizedBox(height: 16),
            Text(
              'MIT License · © ${AppInfo.year} ${AppInfo.developer}',
              style: typography.caption?.copyWith(color: palette.muted),
            ),
          ],
        ),
      ),
      actions: [
        Button(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
