import 'dart:async';

import 'package:drift/native.dart';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/app/home_screen.dart';
import 'package:kaycast/app/startup_gate.dart';
import 'package:kaycast/app/theme.dart';
import 'package:kaycast/core/database/app_database.dart';
import 'package:kaycast/core/database/database_provider.dart';
import 'package:kaycast/core/network/connection.dart';
import 'package:kaycast/features/catalog/domain/entities.dart';
import 'package:kaycast/features/catalog/presentation/catalog_providers.dart';
import 'package:kaycast/features/player/presentation/player_providers.dart';

import 'home_screen_test.dart';

/// No saved channels: the first download hangs, as it does on a network
/// without internet.
class FirstDownloadHangs extends FakeRepository {
  bool hang = true;

  @override
  Future<List<Country>> getCountries() =>
      hang ? Completer<List<Country>>().future : super.getCountries();
}

void main() {
  testWidgets('offline first start says so at once and carries on when back',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FirstDownloadHangs();
    final connection = FakeConnectionChecker()..online = false;
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(repo),
        appDatabaseProvider.overrideWithValue(db),
        playbackProvider.overrideWith(IdlePlayback.new),
        connectionCheckerProvider.overrideWithValue(connection),
      ],
      child: FluentApp(theme: AppTheme.dark, home: const StartupGate()),
    ));
    await tester.pump(const Duration(seconds: 4));
    expect(find.textContaining('Could not load the channel list'),
        findsOneWidget);

    repo.hang = false;
    connection.online = true;
    await tester.pump(Connection.recheckEvery);
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
