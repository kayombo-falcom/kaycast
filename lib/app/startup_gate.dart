import 'dart:ui' show ImageFilter;

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/catalog/presentation/catalog_providers.dart';
import '../features/library/presentation/library_providers.dart';
import '../features/settings/presentation/theme_mode_provider.dart';
import 'home_screen.dart';
import 'theme.dart';

/// Shows the animated logo while the channel list loads, then the app.
/// Reopens the country and theme chosen last time.
class StartupGate extends ConsumerStatefulWidget {
  const StartupGate({super.key});

  @override
  ConsumerState<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends ConsumerState<StartupGate> {
  /// Long enough for the logo to finish building itself.
  static const _minSplash = Duration(milliseconds: 3100);

  bool _ready = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    if (_error != null) setState(() => _error = null);
    try {
      await Future.wait([_load(), Future<void>.delayed(_minSplash)]);
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _load() async {
    final store = ref.read(libraryStoreProvider);
    ref
        .read(themeModeProvider.notifier)
        .restore(await store.setting(AppThemeMode.settingKey));
    final countries = await ref.read(countriesProvider.future);
    final saved = await store.setting(SelectedCountry.settingKey);
    if (saved != null && countries.any((c) => c.code == saved)) {
      ref.read(selectedCountryProvider.notifier).select(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _ready
          ? const HomeScreen()
          : _Splash(
              error: _error,
              onRetry: () {
                ref.invalidate(countriesProvider);
                _start();
              },
            ),
    );
  }
}

/// The logo builds itself: stem rises, arms sweep in, play button pops,
/// then the name. Instant when Windows animations are turned off.
class _Splash extends StatefulWidget {
  const _Splash({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _step(double begin, double end,
          [Curve curve = Curves.easeOutCubic]) =>
      CurvedAnimation(
          parent: _controller, curve: Interval(begin, end, curve: curve));

  static TextStyle _wordStyle(Typography typography, double t) =>
      (typography.display ?? const TextStyle()).copyWith(
        fontSize: 56,
        height: 1,
        fontWeight: FontWeight.w800,
        letterSpacing: 56 * (0.35 * (1 - t) - 0.01),
      );

  Widget _layer(String part, Animation<double> t,
      {Offset from = Offset.zero, double scaleFrom = 1}) {
    return AnimatedBuilder(
      animation: t,
      builder: (context, child) => Opacity(
        opacity: t.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: from * (1 - t.value),
          child: Transform.scale(
            scale: scaleFrom + (1 - scaleFrom) * t.value,
            child: child,
          ),
        ),
      ),
      child: Image.asset('assets/brand/splash/$part.png', width: 220),
    );
  }

  @override
  Widget build(BuildContext context) {
    final typography = FluentTheme.of(context).typography;
    final play = _step(0.375, 0.58, Curves.easeOutBack);
    final glow = _step(0.375, 0.875);
    final ring = _step(0.44, 0.81, Curves.easeOut);
    final name = _step(0.52, 0.81);
    final status = _step(0.7, 0.875);
    final error = widget.error;

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.16),
          radius: 1.1,
          colors: [Color(0xFF10224A), Color(0xFF070E1E), Color(0xFF050B18)],
          stops: [0, 0.55, 1],
        ),
      ),
      alignment: Alignment.center,
      child: FluentTheme(
        data: AppTheme.dark,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 220,
              height: 189,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Soft blue glow behind the logo.
                  Positioned(
                    left: 30,
                    top: 40,
                    child: AnimatedBuilder(
                      animation: glow,
                      builder: (context, child) => Opacity(
                        opacity: (glow.value < 0.6
                                ? glow.value / 0.6 * 0.9
                                : 0.9 - (glow.value - 0.6) / 0.4 * 0.35)
                            .clamp(0.0, 1.0),
                        child: Transform.scale(
                            scale: 0.6 + 0.4 * glow.value, child: child),
                      ),
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                        child: Container(
                          width: 160,
                          height: 120,
                          decoration: const BoxDecoration(
                            color: Color(0xFF1F7DFF),
                            borderRadius:
                                BorderRadius.all(Radius.elliptical(80, 60)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _layer('stem', _step(0.06, 0.29), from: const Offset(0, 33)),
                  _layer('upper', _step(0.19, 0.4),
                      from: const Offset(50, -50)),
                  _layer('lower', _step(0.23, 0.44),
                      from: const Offset(50, 50)),
                  _layer('play', play, scaleFrom: 0.3),
                  // One ring pulse as the play button lands.
                  Positioned(
                    left: 62,
                    top: 62,
                    child: AnimatedBuilder(
                      animation: ring,
                      builder: (context, child) => Opacity(
                        opacity: ring.value == 0 || ring.value == 1
                            ? 0
                            : 0.8 * (1 - ring.value),
                        child: Transform.scale(
                            scale: 0.6 + 1.3 * ring.value, child: child),
                      ),
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFF4FD6FF), width: 2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            // Wide letter spacing tightens as the name settles.
            AnimatedBuilder(
              animation: name,
              builder: (context, child) => Opacity(
                opacity: name.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 14 * (1 - name.value)),
                  child: Text.rich(
                    TextSpan(children: [
                      const TextSpan(
                          text: 'Kay',
                          style: TextStyle(color: AppColors.white)),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.brandLight, AppColors.brand],
                          ).createShader(bounds),
                          child: Text('Cast',
                              style: _wordStyle(typography, name.value)
                                  .copyWith(color: AppColors.white)),
                        ),
                      ),
                    ]),
                    style: _wordStyle(typography, name.value),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: status,
              child: SizedBox(
                width: 260,
                child: error == null
                    ? Column(
                        children: [
                          const ProgressBar(),
                          const SizedBox(height: 12),
                          Text('Loading your channels...',
                              style: typography.caption
                                  ?.copyWith(color: AppColors.accent)),
                        ],
                      )
                    : Column(
                        children: [
                          Text(
                            'Could not load the channel list. Check your '
                            'internet connection.',
                            textAlign: TextAlign.center,
                            style: typography.body,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: widget.onRetry,
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
