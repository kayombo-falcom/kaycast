import 'package:fluent_ui/fluent_ui.dart';

import '../../app/theme.dart';

/// Channel logo on a navy tile in both themes: most logos are made for dark
/// backgrounds and vanish on light ones.
/// Shows the first letter when there is no logo or it fails to load.
class ChannelLogo extends StatelessWidget {
  const ChannelLogo({super.key, required this.name, this.url});

  final String name;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final logo = url;
    return Container(
      width: 44,
      height: 32,
      padding: const EdgeInsets.all(3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: palette.border),
      ),
      child: logo == null
          ? _letter()
          : Image.network(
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
              errorBuilder: (_, __, ___) => _letter(),
            ),
    );
  }

  Widget _letter() => Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: const TextStyle(
            color: AppColors.accent, fontWeight: FontWeight.w600),
      );
}
