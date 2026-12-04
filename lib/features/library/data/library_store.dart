import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// The user's own data, kept on this PC only: favorites, watch history,
/// pinned countries, channels found offline, and small settings.
class LibraryStore {
  LibraryStore(this._db, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// How many channels the watch history keeps.
  static const int historyLimit = 50;

  int get _stamp => _now().toUtc().millisecondsSinceEpoch;

  Future<List<String>> _ids(String sql) async {
    final rows = await _db.customSelect(sql).get();
    return [for (final r in rows) r.data.values.first as String];
  }

  // Favorites

  /// Favorite channel ids, newest first.
  Future<List<String>> favorites() =>
      _ids('SELECT channel_id FROM favorites ORDER BY added_at DESC');

  Future<void> setFavorite(String channelId, bool favorite) => favorite
      ? _db.customStatement(
          'INSERT OR REPLACE INTO favorites (channel_id, added_at) '
          'VALUES (?, ?)',
          [channelId, _stamp])
      : _db.customStatement(
          'DELETE FROM favorites WHERE channel_id = ?', [channelId]);

  // History

  /// Recently watched channel ids, newest first.
  Future<List<String>> history() =>
      _ids('SELECT channel_id FROM history ORDER BY watched_at DESC');

  /// Moves [channelId] to the top and keeps only the newest
  /// [historyLimit] channels.
  Future<void> addToHistory(String channelId) => _db.transaction(() async {
        await _db.customStatement(
            'INSERT OR REPLACE INTO history (channel_id, watched_at) '
            'VALUES (?, ?)',
            [channelId, _stamp]);
        await _db.customStatement('DELETE FROM history WHERE channel_id NOT IN '
            '(SELECT channel_id FROM history ORDER BY watched_at DESC '
            'LIMIT $historyLimit)');
      });

  // Pinned countries

  /// Pinned country codes, in the order they were pinned.
  Future<void> clearHistory() => _db.customStatement('DELETE FROM history');

  Future<void> clearFavorites() =>
      _db.customStatement('DELETE FROM favorites');

  Future<List<String>> pinnedCountries() =>
      _ids('SELECT code FROM pinned_countries ORDER BY pinned_at');

  Future<void> setPinned(String code, bool pinned) => pinned
      ? _db.customStatement(
          'INSERT OR IGNORE INTO pinned_countries (code, pinned_at) '
          'VALUES (?, ?)',
          [code, _stamp])
      : _db.customStatement(
          'DELETE FROM pinned_countries WHERE code = ?', [code]);

  // Offline channels

  /// Channels whose streams all failed, with when that was last checked.
  Future<Map<String, DateTime>> offlineChannels() async {
    final rows = await _db
        .customSelect('SELECT channel_id, checked_at FROM offline_channels')
        .get();
    return {
      for (final r in rows)
        r.read<String>('channel_id'): DateTime.fromMillisecondsSinceEpoch(
            r.read<int>('checked_at'),
            isUtc: true),
    };
  }

  Future<void> setOffline(String channelId, bool offline) => offline
      ? _db.customStatement(
          'INSERT OR REPLACE INTO offline_channels (channel_id, checked_at) '
          'VALUES (?, ?)',
          [channelId, _stamp])
      : _db.customStatement(
          'DELETE FROM offline_channels WHERE channel_id = ?', [channelId]);

  // Settings

  Future<String?> setting(String key) async {
    final row = await _db.customSelect(
        'SELECT value FROM settings WHERE key = ?',
        variables: [Variable.withString(key)]).getSingleOrNull();
    return row?.read<String>('value');
  }

  Future<void> setSetting(String key, String value) => _db.customStatement(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      [key, value]);
}
