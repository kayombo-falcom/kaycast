import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/catalog/presentation/catalog_providers.dart';
import '../features/library/presentation/library_providers.dart';
import 'home_screen.dart';
import 'theme.dart';

/// Shows the animated logo while the channel list loads, then the app.
/// Reopens the country chosen last time.
class StartupGate extends ConsumerStatefulWidget {
  const StartupGate({super.key});

  @override
  ConsumerState<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends ConsumerState<StartupGate> {
  /// Long enough for the logo to finish building itself.
  static const _minSplash = Duration(milliseconds: 1800);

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
    final countries = await ref.read(countriesProvider.future);
    final saved = await ref
        .read(libraryStoreProvider)
        .setting(SelectedCountry.settingKey);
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
    duration: const Duration(milliseconds: 2400),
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
    final name = _step(0.52, 0.8);
    final status = _step(0.7, 0.85);
    final error = widget.error;

    return Container(
      color: AppColors.primary,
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
                children: [
                  _layer('stem', _step(0.06, 0.29), from: const Offset(0, 30)),
                  _layer('upper', _step(0.19, 0.42),
                      from: const Offset(24, -24)),
                  _layer('lower', _step(0.23, 0.46), from: const Offset(24, 24)),
                  _layer('play', _step(0.38, 0.58, Curves.easeOutBack),
                      scaleFrom: 0.3),
                ],
              ),
            ),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: name,
              child: Text.rich(
                const TextSpan(children: [
                  TextSpan(
                      text: 'Kay', style: TextStyle(color: AppColors.white)),
                  TextSpan(
                      text: 'Cast',
                      style: TextStyle(color: AppColors.brandLight)),
                ]),
                style: typography.display?.copyWith(fontWeight: FontWeight.w800),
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
