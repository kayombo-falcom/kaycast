import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// A list row with a soft hover and a brand-tinted selected state.
class SelectableRow extends StatelessWidget {
  const SelectableRow({
    super.key,
    required this.leading,
    required this.title,
    required this.selected,
    required this.onPressed,
    this.subtitle,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final subtitle = this.subtitle;
    final trailing = this.trailing;

    return HoverButton(
      onPressed: onPressed,
      builder: (context, states) => FocusBorder(
        focused: states.contains(WidgetState.focused),
        child: AnimatedContainer(
          duration: kAppTransition,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected
                ? palette.highlight.withValues(alpha: 0.14)
                : states.contains(WidgetState.hovered)
                    ? palette.surface.withValues(alpha: 0.5)
                    : palette.surface.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: selected ? typography.bodyStrong : typography.body,
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            typography.caption?.copyWith(color: palette.muted),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing],
            ],
          ),
        ),
      ),
    );
  }
}
