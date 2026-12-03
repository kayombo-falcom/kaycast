import 'package:fluent_ui/fluent_ui.dart';

/// Channel logo with a letter fallback when there is no logo or it fails.
class ChannelLogo extends StatelessWidget {
  const ChannelLogo({super.key, required this.name, this.url});

  final String name;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 40,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: FluentTheme.of(context).resources.subtleFillColorSecondary,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase()),
    );
    final logo = url;
    if (logo == null) return fallback;
    return SizedBox(
      width: 40,
      height: 28,
      child: Image.network(
        logo,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}
