import 'package:fluent_ui/fluent_ui.dart';

import '../../../../app/theme.dart';

/// Two-letter country code in a soft rounded tile. Windows does not draw
/// flag emoji, so this replaces them.
class CountryCodeBadge extends StatelessWidget {
  const CountryCodeBadge(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      width: 32,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        code,
        style: FluentTheme.of(context)
            .typography
            .caption
            ?.copyWith(color: palette.muted, fontWeight: FontWeight.w600),
      ),
    );
  }
}
