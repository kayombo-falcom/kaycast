import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaycast/core/database/app_database.dart';
import 'package:kaycast/features/library/data/library_store.dart';

void main() {
  late AppDatabase db;
  late LibraryStore store;
  var now = DateTime.utc(2026, 12, 3, 12);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 3, 12);
    store = LibraryStore(db, now: () => now);
  });

  tearDown(() => db.close());

  test('favorites are added newest first and can be removed', () async {
    await store.setFavorite('a', true);
    now = now.add(const Duration(minutes: 1));
    await store.setFavorite('b', true);
    expect(await store.favorites(), ['b', 'a']);

    await store.setFavorite('a', false);
    expect(await store.favorites(), ['b']);
  });

  test('history moves a channel to the top and keeps the newest 50', () async {
    for (var i = 0; i < 55; i++) {
      now = now.add(const Duration(minutes: 1));
      await store.addToHistory('c$i');
    }
    now = now.add(const Duration(minutes: 1));
    await store.addToHistory('c10');

    final history = await store.history();
    expect(history.length, LibraryStore.historyLimit);
    expect(history.first, 'c10');
    expect(history, isNot(contains('c0')));
  });

  test('pinned countries keep the order they were pinned in', () async {
    await store.setPinned('TZ', true);
    now = now.add(const Duration(minutes: 1));
    await store.setPinned('KE', true);
    await store.setPinned('TZ', true); // pinning twice changes nothing
    expect(await store.pinnedCountries(), ['TZ', 'KE']);

    await store.setPinned('TZ', false);
    expect(await store.pinnedCountries(), ['KE']);
  });

  test('offline channels remember when they were checked', () async {
    await store.setOffline('a', true);
    expect(await store.offlineChannels(), {'a': now});

    await store.setOffline('a', false);
    expect(await store.offlineChannels(), isEmpty);
  });

  test('settings are saved and replaced', () async {
    expect(await store.setting('country'), isNull);
    await store.setSetting('country', 'TZ');
    await store.setSetting('country', 'KE');
    expect(await store.setting('country'), 'KE');
  });
}
