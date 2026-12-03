import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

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
        borderRadius: BorderRadius.circular(AppRadius.control),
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
        // Decode at display size: long lists stay light on memory.
        cacheWidth: (40 * MediaQuery.devicePixelRatioOf(context)).round(),
        frameBuilder: (_, child, frame, loadedSync) => loadedSync
            ? child
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: kAppTransition,
                child: child,
              ),
        errorBuilder: (_, __, ___) => fallback,
      ),
    );
  }
}
