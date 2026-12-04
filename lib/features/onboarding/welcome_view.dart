import 'dart:ui' show PlatformDispatcher;

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../shared/widgets/app_logo.dart';
import '../catalog/presentation/catalog_providers.dart';
import '../catalog/presentation/country_picker_dialog.dart';
import '../catalog/presentation/sidebar/country_code_badge.dart';

/// First run: suggests the country from the Windows region, or opens the
/// country picker.
class WelcomeView extends ConsumerWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typography = FluentTheme.of(context).typography;
    final palette = AppPalette.of(context);
    final region = PlatformDispatcher.instance.locale.countryCode;
    final suggested = ref
        .watch(countriesProvider)
        .value
        ?.where((c) => c.code == region)
        .firstOrNull;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(size: 72),
              const SizedBox(height: 16),
              Text('Welcome to KayCast', style: typography.title),
              const SizedBox(height: 8),
              Text(
                'Live TV from around the world. Start with a country; you '
                'can switch any time.',
                textAlign: TextAlign.center,
                style: typography.body?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: 24),
              if (suggested != null) ...[
                HoverButton(
                  onPressed: () => ref
                      .read(homeCountryProvider.notifier)
                      .set(suggested.code),
                  builder: (context, states) => FocusBorder(
                    focused: states.contains(WidgetState.focused),
                    child: AnimatedContainer(
                      duration: kAppTransition,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.highlight.withValues(
                            alpha: states.contains(WidgetState.hovered)
                                ? 0.2
                                : 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.panel),
                        border: Border.all(color: palette.highlight),
                      ),
                      child: Row(
                        children: [
                          CountryCodeBadge(suggested.code),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Start with ${suggested.name}',
                                    style: typography.bodyStrong),
                                Text('Suggested from your Windows region',
                                    style: typography.caption
                                        ?.copyWith(color: palette.muted)),
                              ],
                            ),
                          ),
                          Icon(FluentIcons.chevron_right,
                              size: 12, color: palette.highlight),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                HyperlinkButton(
                  onPressed: () => showCountryPicker(context, home: true),
                  child: const Text('Choose another country'),
                ),
              ] else
                FilledButton(
                  onPressed: () => showCountryPicker(context, home: true),
                  child: const Text('Choose a country'),
                ),
              const SizedBox(height: 24),
              Text(
                'No account needed. Favorites and history stay on this PC.',
                textAlign: TextAlign.center,
                style: typography.caption?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
