import 'package:drift/native.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/app/home_screen.dart';
import 'package:kaycast/app/theme.dart';
import 'package:kaycast/core/database/app_database.dart';
import 'package:kaycast/core/database/database_provider.dart';
import 'package:kaycast/core/errors/failure.dart';
import 'package:kaycast/core/network/connection.dart';
import 'package:kaycast/features/catalog/domain/catalog_repository.dart';
import 'package:kaycast/features/catalog/domain/entities.dart';
import 'package:kaycast/features/catalog/presentation/catalog_providers.dart';
import 'package:kaycast/features/feedback/data/feedback_api.dart';
import 'package:kaycast/features/feedback/presentation/feedback_dialog.dart';
import 'package:kaycast/features/player/presentation/playback_controller.dart';
import 'package:kaycast/features/player/presentation/player_providers.dart';
import 'package:kaycast/shared/widgets/filter_chip.dart';

class FakeRepository implements CatalogRepository {
  int refreshes = 0;
  bool offline = false;

  @override
  Future<List<Country>> getCountries() async => const [
        Country(code: 'KE', name: 'Kenya', flag: ''),
        Country(code: 'TZ', name: 'Tanzania', flag: ''),
      ];

  @override
  Future<List<Channel>> getChannels(String countryCode) async => [
        for (var i = 0; i < 30; i++)
          Channel(
            id: '$countryCode-$i',
            name: 'Channel number $i with a long name',
            countryCode: countryCode,
            categories: const ['news', 'general'],
            streams: const [StreamSource(url: 'https://a/s.m3u8')],
          ),
      ];

  @override
  Future<List<Channel>> allChannels() async =>
      [...await getChannels('KE'), ...await getChannels('TZ')];

  @override
  Future<void> refresh() async {
    refreshes++;
    if (offline) throw const Failure('No internet');
  }

  @override
  Future<DateTime?> lastUpdated() async =>
      DateTime.now().subtract(const Duration(hours: 2));
}

class FakeFeedbackApi implements FeedbackApi {
  final messages = <String>[];

  @override
  Future<void> send({required String message, String? email}) async =>
      messages.add(message);
}

class FakeConnectionChecker implements ConnectionChecker {
  bool online = true;

  @override
  Future<bool> isOnline() async => online;
}

/// No real video player in tests.
class IdlePlayback extends PlaybackController {
  @override
  PlaybackState build() => const PlaybackState();
}

Future<FakeRepository> pumpHome(WidgetTester tester, Size size,
    {FeedbackApi? feedback, FakeConnectionChecker? connection}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = FakeRepository();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      catalogRepositoryProvider.overrideWithValue(repo),
      appDatabaseProvider.overrideWithValue(db),
      playbackProvider.overrideWith(IdlePlayback.new),
      connectionCheckerProvider
          .overrideWithValue(connection ?? FakeConnectionChecker()),
      if (feedback != null) feedbackApiProvider.overrideWithValue(feedback),
    ],
    child: FluentApp(theme: AppTheme.dark, home: const HomeScreen()),
  ));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> chooseTanzania(WidgetTester tester) async {
  await tester.tap(find.text('Choose a country'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextBox).last, 'Tan');
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tanzania'));
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [
    Size(640, 440),
    Size(960, 600),
    Size(1280, 720),
  ]) {
    testWidgets(
        'fits a ${size.width.toInt()}x${size.height.toInt()} window '
        'after picking a country', (tester) async {
      await pumpHome(tester, size);
      // Before a country is chosen, Home suggests channels from everywhere.
      expect(find.text('FEATURED'), findsOneWidget);

      await chooseTanzania(tester);
      expect(find.text('FEATURED IN TANZANIA'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('30 channels'), 200,
          scrollable: find
              .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable))
              .first);
      expect(find.text('30 channels'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every page fits the smallest window', (tester) async {
    await pumpHome(tester, const Size(640, 440));
    await chooseTanzania(tester);

    for (final page in [
      'Search',
      'Favorites',
      'Recently watched',
      'Settings',
      'Home',
    ]) {
      await tester.tap(find.text(page).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: page);
    }
  });

  testWidgets('search finds channels in every country', (tester) async {
    await pumpHome(tester, const Size(1280, 720));
    await chooseTanzania(tester);

    await tester.tap(find.text('Search').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextBox), 'number 5 ');
    await tester.pumpAndSettle();

    expect(find.text('2 channels in 2 countries'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Enter in the Home search plays the first match', (tester) async {
    await pumpHome(tester, const Size(1280, 720));
    await chooseTanzania(tester);

    await tester.enterText(find.byType(TextBox), 'number 7');
    await tester.pumpAndSettle();
    expect(find.text('FEATURED IN TANZANIA'), findsNothing);
    expect(find.text('1 channels'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final container =
        ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
    expect(container.read(selectedChannelProvider)?.id, 'TZ-7');
    expect(tester.takeException(), isNull);
  });

  testWidgets('chip rows can be dragged with the mouse', (tester) async {
    await pumpHome(tester, const Size(640, 440));
    await tester.tap(find.text('Choose a country'));
    await tester.pumpAndSettle();
    final list = find.descendant(
        of: find.byType(FilterChipRow), matching: find.byType(Scrollable));
    expect(tester.state<ScrollableState>(list).position.pixels, 0);

    await tester.drag(find.text('All regions'), const Offset(-200, 0),
        kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(list).position.pixels, greaterThan(0));
  });

  testWidgets('feedback is sent from inside the app', (tester) async {
    final api = FakeFeedbackApi();
    await pumpHome(tester, const Size(1280, 720), feedback: api);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Write a message'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextBox).at(0), 'Great app');
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(api.messages, ['Great app']);
    expect(find.text('Message sent'), findsOneWidget);
  });

  testWidgets('shows an offline banner until the connection is back',
      (tester) async {
    final connection = FakeConnectionChecker()..online = false;
    final repo =
        await pumpHome(tester, const Size(1280, 720), connection: connection);
    repo.offline = true;
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Refresh channels'));
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline"), findsOneWidget);

    connection.online = true;
    await tester.pump(Connection.recheckEvery);
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline"), findsNothing);
    await tester.pump(const Duration(seconds: 10)); // let the message close
  });

  testWidgets('refresh reloads the channel data', (tester) async {
    final repo = await pumpHome(tester, const Size(1280, 720));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Refresh channels'));
    await tester.pumpAndSettle();
    // The message fades in after a short delay.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(repo.refreshes, 1);
    expect(find.text('Channels updated'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 10)); // let the message close
  });
}
