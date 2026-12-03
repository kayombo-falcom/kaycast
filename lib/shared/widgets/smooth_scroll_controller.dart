import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// A [ScrollController] whose mouse wheel glides instead of jumping.
/// Dragging and the scrollbar behave as usual.
class SmoothScrollController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _SmoothScrollPosition(
      physics: physics,
      context: context,
      initialPixels: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }
}

class _SmoothScrollPosition extends ScrollPositionWithSingleContext {
  _SmoothScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  /// Where the current glide ends, so quick wheel turns add up.
  double? _target;

  @override
  void pointerScroll(double delta) {
    final target = ((_target ?? pixels) + delta)
        .clamp(minScrollExtent, maxScrollExtent)
        .toDouble();
    if (target == pixels) return;
    _target = target;
    animateTo(target, duration: kAppTransition, curve: Curves.easeOutCubic)
        .whenComplete(() {
      if (_target == target) _target = null;
    });
  }
}
