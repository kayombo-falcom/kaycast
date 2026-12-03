import 'package:fluent_ui/fluent_ui.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../../shared/widgets/skeleton_pulse.dart';

/// Loading placeholder for the Home grid, in the shape of channel cards.
/// Uses the same grid sizes as the real cards, so nothing jumps on load.
class ChannelGridSkeleton extends StatelessWidget {
  const ChannelGridSkeleton({super.key, this.cards = 10});

  static const gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 240,
    mainAxisSpacing: 20,
    crossAxisSpacing: 16,
    childAspectRatio: 1.15,
  );

  final int cards;

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        gridDelegate: gridDelegate,
        itemCount: cards,
        itemBuilder: (context, i) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AspectRatio(
              aspectRatio: 16 / 9,
              child: SkeletonBox(radius: AppRadius.panel),
            ),
            const SizedBox(height: 10),
            FractionallySizedBox(
              widthFactor: 0.55 + (i * 37 % 30) / 100,
              child: const SkeletonBox(height: 12, radius: AppRadius.small),
            ),
            const SizedBox(height: 8),
            FractionallySizedBox(
              widthFactor: 0.35 + (i * 23 % 25) / 100,
              child: const SkeletonBox(height: 10, radius: AppRadius.small),
            ),
          ],
        ),
      ),
    );
  }
}
