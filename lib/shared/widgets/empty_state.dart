import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// A page with nothing to show yet: icon, title, a short explanation and
/// what to do next.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String message;

  /// The main next step, drawn as a filled button.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Another way out, drawn as a link.
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final action = onAction;
    final secondary = onSecondary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: palette.highlight.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: palette.highlight.withValues(alpha: 0.3)),
                ),
                child: Icon(icon, size: 28, color: palette.highlight),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style:
                    typography.subtitle?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: typography.body
                    ?.copyWith(color: palette.muted, height: 1.5),
              ),
              if (action != null) ...[
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: action,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(actionLabel ?? ''),
                  ),
                ),
              ],
              if (secondary != null) ...[
                const SizedBox(height: 8),
                HyperlinkButton(
                  onPressed: secondary,
                  child: Text(secondaryLabel ?? ''),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
