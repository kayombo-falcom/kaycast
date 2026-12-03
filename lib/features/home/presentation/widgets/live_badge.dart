import 'package:fluent_ui/fluent_ui.dart';

import '../../../../app/theme.dart';

/// Red LIVE pill with a dot, or a dark OFFLINE pill.
class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key, this.offline = false});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: offline ? const Color(0xCC000000) : AppColors.live,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: offline ? AppColors.accent : AppColors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            offline ? 'OFFLINE' : 'LIVE',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
