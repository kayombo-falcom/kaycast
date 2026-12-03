import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/app/home_screen.dart';
import 'package:kaycast/app/theme.dart';
import 'package:kaycast/features/catalog/domain/catalog_repository.dart';
import 'package:kaycast/features/catalog/domain/entities.dart';
import 'package:kaycast/features/catalog/presentation/catalog_providers.dart';
import 'package:kaycast/features/player/presentation/playback_controller.dart';
import 'package:kaycast/features/player/presentation/player_providers.dart';

class FakeRepository implements CatalogRepository {
  int refreshes = 0;

  @override
  Future<List<Country>> getCountries() async => const [
        Country(code: 'TZ', name: 'Tanzania', flag: ''),
        Country(code: 'KE', name: 'Kenya', flag: ''),
      ];

  @override
  Future<List<Channel>> getChannels(String countryCode) async => [
        for (var i = 0; i < 30; i++)
          Channel(
            id: 'c$i',
            name: 'Channel number $i with a long name',
            countryCode: countryCode,
            categories: const ['news', 'general'],
            streams: const [StreamSource(url: 'https://a/s.m3u8')],
          ),
      ];

  @override
  Future<void> refresh() async => refreshes++;
}

/// No real video player in tests.
class IdlePlayback extends PlaybackController {
  @override
  PlaybackState build() => const PlaybackState();
}

Future<FakeRepository> pumpHome(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = FakeRepository();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      catalogRepositoryProvider.overrideWithValue(repo),
      playbackProvider.overrideWith(IdlePlayback.new),
    ],
    child: FluentApp(theme: AppTheme.dark, home: const HomeScreen()),
  ));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  for (final size in const [Size(960, 600), Size(1280, 720), Size(700, 500)]) {
    testWidgets(
        'fits a ${size.width.toInt()}x${size.height.toInt()} window '
        'after picking a country', (tester) async {
      await pumpHome(tester, size);
      await tester.tap(find.text('Tanzania'));
      await tester.pumpAndSettle();

      expect(find.text('30 channels'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('refresh reloads the channel data', (tester) async {
    final repo = await pumpHome(tester, const Size(1280, 720));
    await tester.tap(find.byTooltip('Refresh channels'));
    await tester.pumpAndSettle();

    expect(repo.refreshes, 1);
    expect(find.text('Channels updated'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 10)); // let the message close
  });
}
