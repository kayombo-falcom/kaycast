import 'package:fluent_ui/fluent_ui.dart';

/// The KayCast mark, in the version made for the current light or dark
/// background, so the stem never fades into the page.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = FluentTheme.of(context).brightness == Brightness.dark;
    return Image.asset(
      dark
          ? 'assets/icons/kaycast-mark.png'
          : 'assets/icons/kaycast-mark-on-light.png',
      width: size,
      semanticLabel: 'KayCast',
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
    );
  }
}
