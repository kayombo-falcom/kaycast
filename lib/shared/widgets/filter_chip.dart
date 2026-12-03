import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/gestures.dart';

import '../../app/theme.dart';
import 'smooth_scroll_controller.dart';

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
              borderRadius: BorderRadius.circular(AppRadius.pill),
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

/// Filter chips in one horizontal line. Scrolls sideways when they don't
/// fit: drag, or use the mouse wheel.
class FilterChipRow extends StatefulWidget {
  const FilterChipRow({super.key, required this.children});

  final List<Widget> children;

  @override
  State<FilterChipRow> createState() => _FilterChipRowState();
}

class _FilterChipRowState extends State<FilterChipRow> {
  final _scroll = SmoothScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Turns the vertical wheel into sideways scrolling over the chips.
  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.maxScrollExtent == 0) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      position.pointerScroll((event as PointerScrollEvent).scrollDelta.dy);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _onWheel,
      child: SizedBox(
        height: 34,
        // Desktop lists ignore mouse drags by default; let the chips be
        // dragged sideways too.
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context)
              .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
          child: ListView.separated(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            itemCount: widget.children.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => widget.children[i],
          ),
        ),
      ),
    );
  }
}
