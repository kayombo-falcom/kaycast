import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// A heading above a grid of channels, with an optional muted [count].
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.count});

  final String title;
  final String? count;

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final count = this.count;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    typography.subtitle?.copyWith(fontWeight: FontWeight.w800)),
          ),
          if (count != null) ...[
            const SizedBox(width: 12),
            Text(count,
                style: typography.body
                    ?.copyWith(color: AppPalette.of(context).muted)),
          ],
        ],
      ),
    );
  }
}
