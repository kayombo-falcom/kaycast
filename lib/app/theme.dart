import 'package:fluent_ui/fluent_ui.dart';

/// The KayCast palette. Use these instead of new colours.
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF202B36);
  static const Color surface = Color(0xFF303D49);
  static const Color accent = Color(0xFFAAB4BD);
  static const Color light = Color(0xFFE8ECEF);
  static const Color white = Color(0xFFFFFFFF);

  /// Between [primary] and [accent]: secondary text in light mode, readable
  /// on white (6:1) and on [light] (5:1).
  static const Color slate = Color(0xFF5A6570);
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

  /// Faint tint for hovered controls.
  Color get hover => Color.alphaBlend(text.withValues(alpha: 0.06), surface);

  static AppPalette of(BuildContext context) =>
      FluentTheme.of(context).brightness == Brightness.dark ? dark : light;

  static const AppPalette dark = AppPalette(
    background: AppColors.primary,
    surface: AppColors.surface,
    text: AppColors.light,
    muted: AppColors.accent,
    border: Color(0x1AE8ECEF),
  );

  static const AppPalette light = AppPalette(
    background: AppColors.white,
    surface: AppColors.light,
    text: AppColors.primary,
    muted: AppColors.slate,
    border: Color(0x1A202B36),
  );
}

/// Corner radii, so every control has the same soft shape.
class AppRadius {
  const AppRadius._();

  static const double control = 8;
  static const double panel = 12;
}

/// Duration for small UI transitions.
const Duration kAppTransition = Duration(milliseconds: 200);

/// App-wide look, in dark and light.
class AppTheme {
  const AppTheme._();

  static final FluentThemeData dark = _build(
    Brightness.dark,
    AppPalette.dark,
    highlight: AppColors.accent,
    resources: const ResourceDictionary.dark(
      textFillColorPrimary: AppColors.light,
      textFillColorSecondary: AppColors.accent,
      solidBackgroundFillColorBase: AppColors.primary,
      cardBackgroundFillColorDefault: AppColors.surface,
      cardStrokeColorDefault: Color(0x1AE8ECEF),
      dividerStrokeColorDefault: Color(0x1AE8ECEF),
      controlStrokeColorDefault: Color(0x1AE8ECEF),
    ),
  );

  static final FluentThemeData light = _build(
    Brightness.light,
    AppPalette.light,
    highlight: AppColors.primary,
    resources: const ResourceDictionary.light(
      textFillColorPrimary: AppColors.primary,
      textFillColorSecondary: AppColors.slate,
      solidBackgroundFillColorBase: AppColors.white,
      cardBackgroundFillColorDefault: AppColors.white,
      cardStrokeColorDefault: Color(0x1A202B36),
      dividerStrokeColorDefault: Color(0x1A202B36),
      controlStrokeColorDefault: Color(0x1A202B36),
    ),
  );

  static FluentThemeData _build(
    Brightness brightness,
    AppPalette palette, {
    required Color highlight,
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
          shade: highlight,
      }),
      scaffoldBackgroundColor: palette.background,
      micaBackgroundColor: palette.background,
      cardColor: palette.surface,
      menuColor: palette.surface,
      typography: Typography.fromBrightness(
          brightness: brightness, color: palette.text),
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
        iconButtonStyle: ButtonStyle(
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          )),
        ),
      ),
    );
  }
}
