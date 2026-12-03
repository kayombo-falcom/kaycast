import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// A rounded pill for filters such as categories. Selected: brand outline
/// and tint.
class FilterChip extends StatelessWidget {
  const FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final typography = FluentTheme.of(context).typography;
    return Semantics(
      selected: selected,
      button: true,
      child: HoverButton(
        onPressed: onPressed,
        builder: (context, states) => FocusBorder(
          focused: states.contains(WidgetState.focused),
          child: AnimatedContainer(
            duration: kAppTransition,
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? palette.highlight.withValues(alpha: 0.16)
                  : states.contains(WidgetState.hovered)
                      ? palette.surface
                      : palette.surface.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                  color: selected ? palette.highlight : palette.border),
            ),
            child: Text(
              label,
              style: (selected ? typography.bodyStrong : typography.body)
                  ?.copyWith(color: selected ? palette.text : palette.muted),
            ),
          ),
        ),
      ),
    );
  }
}
