import 'package:fluent_ui/fluent_ui.dart';

/// The KayCast palette, taken from the logo. Use these instead of new
/// colours.
class AppColors {
  const AppColors._();

  /// Navy: the dark-mode background.
  static const Color primary = Color(0xFF0B1426);

  /// Raised navy: rows, inputs and buttons in dark mode.
  static const Color surface = Color(0xFF16233F);

  /// Secondary text and icons in dark mode (7:1 on [primary]).
  static const Color accent = Color(0xFFA9B4C8);

  /// Main text in dark mode.
  static const Color light = Color(0xFFE8EDF6);
  static const Color white = Color(0xFFFFFFFF);

  /// Secondary text in light mode, readable on white (6:1).
  static const Color slate = Color(0xFF55617A);

  /// Logo blue: selection, focus and the main button in light mode.
  static const Color brand = Color(0xFF1463F3);

  /// Logo cyan-blue: selection and focus in dark mode.
  static const Color brandLight = Color(0xFF3DBBFF);

  /// The LIVE badge.
  static const Color live = Color(0xFFE5484D);

  /// "Up to date" status dot.
  static const Color online = Color(0xFF34D399);

  /// Warnings such as a slow or unstable stream.
  static const Color warning = Color(0xFFF5A524);
}

/// The colours a screen uses, for the current light or dark mode.
/// Read with `AppPalette.of(context)`.
class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.text,
    required this.muted,
    required this.border,
    required this.highlight,
  });

  /// App background.
  final Color background;

  /// Selected rows, hover, inputs and buttons.
  final Color surface;

  /// Main text.
  final Color text;

  /// Secondary text and icons.
  final Color muted;

  /// Subtle 1px borders.
  final Color border;

  /// Brand blue for selected items and links.
  final Color highlight;

  /// Faint tint for hovered controls.
  Color get hover => Color.alphaBlend(text.withValues(alpha: 0.06), surface);

  static AppPalette of(BuildContext context) =>
      FluentTheme.of(context).brightness == Brightness.dark ? dark : light;

  static const AppPalette dark = AppPalette(
    background: AppColors.primary,
    surface: AppColors.surface,
    text: AppColors.light,
    muted: AppColors.accent,
    border: Color(0x1AE8EDF6),
    highlight: AppColors.brandLight,
  );

  /// Cool blue-grey canvas with white surfaces on it, so cards and inputs
  /// stand out instead of everything being white.
  static const AppPalette light = AppPalette(
    background: Color(0xFFF2F5FA),
    surface: AppColors.white,
    text: AppColors.primary,
    muted: AppColors.slate,
    border: Color(0x1A0B1426),
    highlight: AppColors.brand,
  );
}

/// Corner radii: small for badges, control for buttons and inputs, panel
/// for cards and the player, large for the Home hero, pill for chips.
class AppRadius {
  const AppRadius._();

  static const double small = 6;

  static const double control = 8;

  static const double panel = 12;

  static const double large = 16;

  static const double pill = 999;
}

/// Duration for small UI transitions.
const Duration kAppTransition = Duration(milliseconds: 200);

/// App-wide look, in dark and light.
class AppTheme {
  const AppTheme._();

  static final FluentThemeData dark = _build(
    Brightness.dark,
    AppPalette.dark,
    resources: const ResourceDictionary.dark(
      textFillColorPrimary: AppColors.light,
      textFillColorSecondary: AppColors.accent,
      solidBackgroundFillColorBase: AppColors.primary,
      cardBackgroundFillColorDefault: AppColors.surface,
      cardStrokeColorDefault: Color(0x1AE8EDF6),
      dividerStrokeColorDefault: Color(0x1AE8EDF6),
      controlStrokeColorDefault: Color(0x1AE8EDF6),
    ),
  );

  static final FluentThemeData light = _build(
    Brightness.light,
    AppPalette.light,
    resources: const ResourceDictionary.light(
      textFillColorPrimary: AppColors.primary,
      textFillColorSecondary: AppColors.slate,
      solidBackgroundFillColorBase: Color(0xFFF2F5FA),
      cardBackgroundFillColorDefault: AppColors.white,
      cardStrokeColorDefault: Color(0x1A0B1426),
      dividerStrokeColorDefault: Color(0x1A0B1426),
      controlStrokeColorDefault: Color(0x1A0B1426),
    ),
  );

  /// Segoe UI for text; Montserrat, the logo's font, for headings.
  static Typography _typography(Brightness brightness, AppPalette palette) {
    final base =
        Typography.fromBrightness(brightness: brightness, color: palette.text);
    TextStyle? heading(TextStyle? style) =>
        style?.copyWith(fontFamily: 'Montserrat', fontWeight: FontWeight.w800);
    return base.merge(Typography.raw(
      display: heading(base.display),
      titleLarge: heading(base.titleLarge),
      title: heading(base.title),
      subtitle: heading(base.subtitle)?.copyWith(fontWeight: FontWeight.w700),
    ));
  }

  static FluentThemeData _build(
    Brightness brightness,
    AppPalette palette, {
    required ResourceDictionary resources,
  }) {
    return FluentThemeData(
      brightness: brightness,
      accentColor: AccentColor.swatch({
        for (final shade in const [
          'darkest',
          'darker',
          'dark',
          'normal',
          'light',
          'lighter',
          'lightest',
        ])
          shade: AppColors.brand,
      }),
      scaffoldBackgroundColor: palette.background,
      micaBackgroundColor: palette.background,
      cardColor: palette.surface,
      menuColor: palette.surface,
      typography: _typography(brightness, palette),
      resources: resources,
      buttonTheme: ButtonThemeData(
        defaultButtonStyle: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)
                ? palette.hover
                : palette.surface,
          ),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
            side: BorderSide(color: palette.border),
          )),
        ),
        filledButtonStyle: ButtonStyle(
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          )),
        ),
        iconButtonStyle: ButtonStyle(
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          )),
        ),
      ),
    );
  }
}
