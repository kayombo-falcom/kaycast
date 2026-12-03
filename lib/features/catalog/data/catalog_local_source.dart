import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/entities.dart';
import 'catalog_mapper.dart';

/// Saves the joined catalog in SQLite and reads it back.
class CatalogLocalSource {
  CatalogLocalSource(this._db);

  final AppDatabase _db;

  static const String _syncKey = 'catalog';

  /// When the catalog was last saved, or null if it never was.
  Future<DateTime?> lastSyncedAt() async {
    final row = await (_db.select(_db.syncInfoRows)
          ..where((t) => t.key.equals(_syncKey)))
        .getSingleOrNull();
    return row?.lastSyncedAt;
  }

  /// Replaces the whole cached catalog in one transaction.
  Future<void> save(CatalogData data, DateTime syncedAt) {
    return _db.transaction(() async {
      await _db.delete(_db.streamRows).go();
      await _db.delete(_db.channelRows).go();
      await _db.delete(_db.countryRows).go();

      await _db.batch((b) {
        b.insertAll(_db.countryRows, [
          for (final c in data.countries)
            CountryRowsCompanion.insert(
                code: c.code, name: c.name, flag: c.flag),
        ]);
        for (final channels in data.channelsByCountry.values) {
          b.insertAll(_db.channelRows, [
            for (final c in channels)
              ChannelRowsCompanion.insert(
                id: c.id,
                name: c.name,
                countryCode: c.countryCode,
                categories: c.categories.join(','),
                logoUrl: Value(c.logoUrl),
              ),
          ]);
          b.insertAll(_db.streamRows, [
            for (final c in channels)
              for (final s in c.streams)
                StreamRowsCompanion.insert(
                  channelId: c.id,
                  url: s.url,
                  referrer: Value(s.referrer),
                  userAgent: Value(s.userAgent),
                  quality: Value(s.quality),
                ),
          ]);
        }
        b.insert(
          _db.syncInfoRows,
          SyncInfoRowsCompanion.insert(key: _syncKey, lastSyncedAt: syncedAt),
          mode: InsertMode.insertOrReplace,
        );
      });
    });
  }

  /// The cached catalog, or null if nothing has been saved yet.
  Future<CatalogData?> load() async {
    if (await lastSyncedAt() == null) return null;

    final countryRows = await (_db.select(_db.countryRows)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    final channelRows = await _db.select(_db.channelRows).get();
    final streamRows = await (_db.select(_db.streamRows)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    final streamsByChannel = <String, List<StreamSource>>{};
    for (final s in streamRows) {
      streamsByChannel.putIfAbsent(s.channelId, () => []).add(StreamSource(
            url: s.url,
            referrer: s.referrer,
            userAgent: s.userAgent,
            quality: s.quality,
          ));
    }

    final byCountry = <String, List<Channel>>{};
    for (final c in channelRows) {
      byCountry.putIfAbsent(c.countryCode, () => []).add(Channel(
            id: c.id,
            name: c.name,
            countryCode: c.countryCode,
            categories:
                c.categories.isEmpty ? const [] : c.categories.split(','),
            streams: streamsByChannel[c.id] ?? const [],
            logoUrl: c.logoUrl,
          ));
    }
    for (final list in byCountry.values) {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    return CatalogData(
      countries: [
        for (final c in countryRows)
          Country(code: c.code, name: c.name, flag: c.flag),
      ],
      channelsByCountry: byCountry,
    );
  }
}
