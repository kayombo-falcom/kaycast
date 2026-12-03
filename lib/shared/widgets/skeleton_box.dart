import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// A placeholder block in the shape of content that is still loading.
/// Put a group of these inside one `SkeletonPulse`.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.radius = AppRadius.control,
  });

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
