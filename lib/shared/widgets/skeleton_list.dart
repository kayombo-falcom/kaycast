import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';
import 'skeleton_box.dart';
import 'skeleton_pulse.dart';

/// Loading placeholder for a list of channel or country rows: logo tile,
/// name and a shorter second line, at the real row height.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.rows = 8, this.rowHeight = 56});

  final int rows;
  final double rowHeight;

  @override
  Widget build(BuildContext context) {
    return SkeletonPulse(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemExtent: rowHeight,
        itemCount: rows,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              const SkeletonBox(width: 44, height: 32, radius: AppRadius.small),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Varied widths look like real names.
                    FractionallySizedBox(
                      widthFactor: 0.5 + (i * 37 % 40) / 100,
                      child: const SkeletonBox(
                          height: 12, radius: AppRadius.small),
                    ),
                    if (rowHeight > 44) ...[
                      const SizedBox(height: 8),
                      FractionallySizedBox(
                        widthFactor: 0.3 + (i * 23 % 25) / 100,
                        child: const SkeletonBox(
                            height: 10, radius: AppRadius.small),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
