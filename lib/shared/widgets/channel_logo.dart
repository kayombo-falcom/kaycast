import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import 'logo_tile_color.dart';

/// Channel logo on a tile coloured to suit it.
/// Shows the first letter when there is no logo or it fails to load.
class ChannelLogo extends ConsumerWidget {
  const ChannelLogo({super.key, required this.name, this.url});

  final String name;
  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final logo = url;
    // Decode at display size: long lists stay light on memory.
    final width = (40 * MediaQuery.devicePixelRatioOf(context)).round();
    final tile = logoTileColor(context, ref, logo, width);
    return AnimatedContainer(
      duration: kAppTransition,
      width: 44,
      height: 32,
      padding: const EdgeInsets.all(3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tile,
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: palette.border),
      ),
      child: logo == null
          ? _letter(palette)
          : Image.network(
              logo,
              fit: BoxFit.contain,
              cacheWidth: width,
              frameBuilder: (_, child, frame, loadedSync) => loadedSync
                  ? child
                  : AnimatedOpacity(
                      opacity: frame == null ? 0 : 1,
                      duration: kAppTransition,
                      child: child,
                    ),
              errorBuilder: (_, __, ___) => _letter(palette),
            ),
    );
  }

  Widget _letter(AppPalette palette) => Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(color: palette.muted, fontWeight: FontWeight.w600),
      );
}
