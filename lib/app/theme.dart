import 'package:fluent_ui/fluent_ui.dart';

/// App-wide look. Dark by default so the video stands out.
class AppTheme {
  const AppTheme._();

  static final FluentThemeData dark = FluentThemeData(
    brightness: Brightness.dark,
    accentColor: Colors.blue,
  );

  static final FluentThemeData light = FluentThemeData(
    brightness: Brightness.light,
    accentColor: Colors.blue,
  );
}
