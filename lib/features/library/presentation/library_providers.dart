import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../usage/presentation/usage_providers.dart';
import '../data/library_store.dart';

final libraryStoreProvider = Provider<LibraryStore>(
  (ref) => LibraryStore(ref.watch(appDatabaseProvider)),
);

/// Favorite channel ids, newest first.
class Favorites extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() => ref.watch(libraryStoreProvider).favorites();

  Future<void> toggle(String channelId) async {
    final current = state.value ?? const <String>[];
    final add = !current.contains(channelId);
    state = AsyncData(
        add ? [channelId, ...current] : ([...current]..remove(channelId)));
    if (add) ref.read(usageProvider).track('favorite_added');
    await ref.read(libraryStoreProvider).setFavorite(channelId, add);
  }

  Future<void> clear() async {
    state = const AsyncData([]);
    await ref.read(libraryStoreProvider).clearFavorites();
  }
}

final favoritesProvider =
    AsyncNotifierProvider<Favorites, List<String>>(Favorites.new);

/// Recently watched channel ids, newest first.
class History extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() => ref.watch(libraryStoreProvider).history();

  Future<void> add(String channelId) async {
    final current = state.value ?? const <String>[];
    state = AsyncData([
      channelId,
      ...current.where((id) => id != channelId),
    ].take(LibraryStore.historyLimit).toList());
    await ref.read(libraryStoreProvider).addToHistory(channelId);
  }

  Future<void> clear() async {
    state = const AsyncData([]);
    await ref.read(libraryStoreProvider).clearHistory();
  }
}

final historyProvider =
    AsyncNotifierProvider<History, List<String>>(History.new);

/// Pinned country codes, in the order they were pinned.
class PinnedCountries extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() =>
      ref.watch(libraryStoreProvider).pinnedCountries();

  Future<void> toggle(String code) async {
    final current = state.value ?? const <String>[];
    final add = !current.contains(code);
    state = AsyncData(add ? [...current, code] : ([...current]..remove(code)));
    await ref.read(libraryStoreProvider).setPinned(code, add);
  }
}

final pinnedCountriesProvider =
    AsyncNotifierProvider<PinnedCountries, List<String>>(PinnedCountries.new);

/// Channels found offline, with when that was last checked. A channel
/// leaves this list as soon as it plays again.
class OfflineChannels extends AsyncNotifier<Map<String, DateTime>> {
  @override
  Future<Map<String, DateTime>> build() =>
      ref.watch(libraryStoreProvider).offlineChannels();

  Future<void> set(String channelId, bool offline) async {
    final current = state.value ?? const <String, DateTime>{};
    if (!offline && !current.containsKey(channelId)) return;
    final next = {...current}..remove(channelId);
    if (offline) next[channelId] = DateTime.now().toUtc();
    state = AsyncData(next);
    await ref.read(libraryStoreProvider).setOffline(channelId, offline);
  }
}

final offlineChannelsProvider =
    AsyncNotifierProvider<OfflineChannels, Map<String, DateTime>>(
        OfflineChannels.new);

/// Whether Favorites and Recently watched show tiles instead of a list.
/// Remembered for the next launch.
class CollectionTiles extends Notifier<bool> {
  static const String settingKey = 'collection_tiles';

  @override
  bool build() => false;

  void restore(String? saved) => state = saved == 'true';

  void toggle() {
    state = !state;
    ref.read(libraryStoreProvider).setSetting(settingKey, '$state');
  }
}

final collectionTilesProvider =
    NotifierProvider<CollectionTiles, bool>(CollectionTiles.new);
