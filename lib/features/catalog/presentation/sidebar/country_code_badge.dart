import 'package:country_flags/country_flags.dart';
import 'package:fluent_ui/fluent_ui.dart';

import '../../../../app/theme.dart';

/// The country's flag in a small rounded frame, so white flags keep an
/// edge. Windows does not draw flag emoji, so the flags are bundled; a code
/// without a flag shows as letters instead.
class CountryCodeBadge extends StatelessWidget {
  const CountryCodeBadge(this.code, {super.key});

  final String code;

  static const double _width = 30;
  static const double _height = 20;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    // The channel data calls the United Kingdom "UK"; ISO says "GB".
    final iso = code == 'UK' ? 'GB' : code;
    final hasFlag = FlagCode.fromCountryCode(iso) != null;
    return Semantics(
      label: code,
      child: Container(
        width: _width,
        height: _height,
        alignment: Alignment.center,
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.small),
          border: Border.all(color: palette.border),
        ),
        child: hasFlag
            ? ExcludeSemantics(
                child: CountryFlag.fromCountryCode(
                  iso,
                  theme: const ImageTheme(
                    width: _width,
                    height: _height,
                    shape: RoundedRectangle(AppRadius.small),
                  ),
                ),
              )
            : Text(
                code,
                style: FluentTheme.of(context).typography.caption?.copyWith(
                    color: palette.muted, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }
}
